use BDD::Behave;
use SpecHelpers;
use Template::HAML;
use Template::HAML::Config;
use Template::HAML::DirectCodegen;
use Template::HAML::X;

describe 'the first direct render of a template', {
  let(:config, { Template::HAML::Config.new(:emit<direct>) });

  context 'when every Raku expression compiles', {
    let(:eval-count, {
      my $before = direct-eval-count;

      HAML.render(
        :src(q:to/HAML/),
          %h1= $title
          %a{|%(href => $base ~ "/deals")} deals
          - if $items.elems > 1
            %p= $items.elems ~ " items"
          %ul
            - for $items.list -> $item
              %li= $item.uc
          = $footer ~ "!"
          HAML
        :locals(%( title => 'Deals', base => '/app', items => <a b c>, footer => 'end' )),
        :config(config),
      );

      direct-eval-count() - $before;
    });

    it 'runs one EVAL', {
      expect(eval-count).to.be(1);
    }
  }

  context 'when one Raku expression does not compile', {
    let(:error, {
      trap-eval({
        HAML.render(
          :src(q:to/HAML/),
            %h1= $title
            %p
              = no_such_sub_xyzzy()
            HAML
          :locals(%( title => 'Deals' )),
          :config(config),
        )
      })
    });

    it 'raises X::HAML::Eval with the line of that expression', {
      expect(error.line).to.be(3);
    }

    it 'raises X::HAML::Eval with the column of that expression', {
      expect(error.column).to.be(1);
    }
  }
}
