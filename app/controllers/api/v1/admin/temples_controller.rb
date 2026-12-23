module Api
  module V1
    module Admin
      class TemplesController < BaseController
        include NearbySpotLookup

        # 編集フォーム用。公開の詳細と違い、日本語の列と *_en 列を両方そのまま返す。
        def show
          render_temple(Temple.find(params[:id]))
        end

        def create
          temple = Temple.new(temple_params)
          if temple.save
            render_temple(temple, status: :created)
          else
            render_unprocessable(temple)
          end
        end

        def update
          temple = Temple.find(params[:id])
          if temple.update(temple_params)
            render_temple(temple)
          else
            render_unprocessable(temple)
          end
        end

        def destroy
          temple = Temple.find(params[:id])
          temple.destroy!
          head :no_content
        end

        private

        def temple_params
          params.require(:temple).permit(
            :name, :description, :address, :access, :phone_number,
            :business_hours, :holiday, :homepage, :img,
            :latitude, :longitude,
            :name_en, :description_en, :address_en, :access_en, :business_hours_en, :holiday_en,
            area_ids: []
          )
        end

        # 取得・作成・更新の戻りは読み取り系の詳細契約（TempleDetailSerializer）に *_en 列を足した形にする。
        def render_temple(temple, status: :ok)
          render_resource(
            temple,
            serializer: AdminTempleDetailSerializer,
            root: :temple,
            status: status,
            serializer_params: {
              likes_count: temple.temple_likes.size,
              nearby_greenteas: nearby_greenteas_for(temple),
              liked_by_current_user: current_user.temple_likes.exists?(temple_id: temple.id),
              current_user_id: current_user.id
            }
          )
        end
      end
    end
  end
end
