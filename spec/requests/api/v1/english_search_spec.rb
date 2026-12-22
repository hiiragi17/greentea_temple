require 'rails_helper'

RSpec.describe 'Api::V1 English search', type: :request do
  def ids(path, root, query)
    get path, params: { q: query, locale: 'en' }
    expect(response).to have_http_status(:ok)
    response.parsed_body[root].pluck('id')
  end

  {
    greentea: { path: '/api/v1/greenteas', root: 'greenteas', taxonomy: :genre, join: :greentea_genre, association: 'genres' },
    temple: { path: '/api/v1/temples', root: 'temples', taxonomy: :area, join: :temple_area, association: 'areas' }
  }.each do |spot, config|
    describe "GET #{config[:path]}" do
      let!(:target) do
        create(spot, name: '宇治の一軒', name_en: 'Uji House', description_en: 'Stone garden',
                     address_en: 'Byodoin Street', access_en: 'Keihan Line')
      end

      let!(:other) { create(spot, name: '祇園の一軒', name_en: 'Gion House') }

      %w[name description address access].zip(%w[Uji Stone Byodoin Keihan]).each do |column, keyword|
        it "searches #{column}_en" do
          expect(ids(config[:path], config[:root], { "#{column}_en_cont" => keyword })).to eq([target.id])
        end
      end

      it 'searches Japanese and English columns together with multiple keywords' do
        create(spot, name: '嵐山の一軒', name_en: 'Arashiyama House')
        q = { 'name_or_name_en_cont_any' => 'Uji 祇園' }

        expect(ids(config[:path], config[:root], q)).to contain_exactly(target.id, other.id)
      end

      it "searches #{config[:association]} by English name" do
        taxonomy = create(config[:taxonomy], name: '分類', name_en: 'Parfait')
        create(config[:join], spot => target, config[:taxonomy] => taxonomy)
        unrelated = create(config[:taxonomy], name: '別分類', name_en: 'Matcha')
        create(config[:join], spot => other, config[:taxonomy] => unrelated)

        q = { "#{config[:association]}_name_or_#{config[:association]}_name_en_cont" => 'Parfait' }

        expect(ids(config[:path], config[:root], q)).to eq([target.id])
      end
    end
  end
end
