class Demo1sController < ApplicationController
  before_action :set_demo1, only: %i[ show edit update destroy ]

  def index
    load_demo1s
  end

  def show
  end

  def new
    @demo1 = Demo1.new
  end

  def edit
  end

  def create
    @demo1 = Demo1.new(demo1_params)

    if @demo1.save
      respond_to do |format|
        format.html { redirect_to demo1_path(@demo1, request.query_parameters), notice: "Demo1 was successfully created." }
        format.turbo_stream { flash.now[:notice] = "Demo1 was successfully created." }
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @demo1.update(demo1_params)
      respond_to do |format|
        format.html { redirect_to demo1_path(@demo1, request.query_parameters), notice: "Demo1 was successfully updated." }
        format.turbo_stream { flash.now[:notice] = "Demo1 was successfully updated." }
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @demo1.destroy!
    respond_to do |format|
      format.html { redirect_to demo1s_path(request.query_parameters), notice: "Demo1 was successfully deleted.", status: :see_other }
      format.turbo_stream do
        load_demo1s
        flash.now[:notice] = "Demo1 was successfully deleted."
      end
    end
  end

  private

    def set_demo1
      @demo1 = Demo1.find(params[:id])
    end

    def load_demo1s
      @q = Demo1.ransack(params[:q])
      @pagy, @demo1s = pagy(:offset, @q.result.order(created_at: :desc), **pagy_index_options(demo1s_path))
    end

    def demo1_params
      params.require(:demo1).permit(:title, :body, :active)
    end
end
