class Demo3sController < ApplicationController
  before_action :set_demo3, only: %i[ update destroy ]

  def index
    load_demo3s
  end

  def create
    @demo3 = Demo3.new(demo3_params)

    if @demo3.save
      respond_to do |format|
        format.html { redirect_to demo3s_path(request.query_parameters), notice: "Demo3 was successfully created." }
        format.turbo_stream do
          load_demo3s
          flash.now[:notice] = "Demo3 was successfully created."
        end
      end
    else
      load_demo3s
      render :index, status: :unprocessable_entity
    end
  end

  def update
    if @demo3.update(demo3_params)
      respond_to do |format|
        format.html { redirect_to demo3s_path(request.query_parameters), notice: "Demo3 was successfully updated." }
        format.turbo_stream do
          load_demo3s
          flash.now[:notice] = "Demo3 was successfully updated."
        end
      end
    else
      load_demo3s
      render :index, status: :unprocessable_entity
    end
  end

  def destroy
    @demo3.destroy!
    respond_to do |format|
      format.html { redirect_to demo3s_path(request.query_parameters), notice: "Demo3 was successfully deleted.", status: :see_other }
      format.turbo_stream do
        load_demo3s
        flash.now[:notice] = "Demo3 was successfully deleted."
      end
    end
  end

  private

    def set_demo3
      @demo3 = Demo3.find(params[:id])
    end

    def load_demo3s
      @q = Demo3.ransack(params[:q])
      @pagy, @demo3s = pagy(:offset, @q.result.order(created_at: :desc), **pagy_index_options(demo3s_path))
    end

    def demo3_params
      params.require(:demo3).permit(:title, :body, :active)
    end
end
