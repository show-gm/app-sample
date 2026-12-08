# app/controllers/recipes_controller.rb

class RecipesController < ApplicationController
  # ログインユーザーのみアクセス可能
  before_action :authenticate_user!, only: [:new, :create] 
  before_action :check_owner, only: [:edit, :update]
  
  def index
    @recipes = Recipe.all.order(id: :desc)
  end

  def search
    if params[:keyword].present?
      @recipes = Recipe.where('title LIKE ?', "%#{params[:keyword]}%")
    else
      @recipes = Recipe.all.order(id: :desc)
    end
  end

  def new
    @recipe = Recipe.new
  end
  
  def create
    # 正しいロジック：インスタンス作成後、saveを試みる
    # レシピ作成者（current_user）を紐づける処理を追加しても良いですが、今回はシンプルに保存のみを実装します。
    @recipe = current_user.recipes.build(recipe_params)

    if @recipe.save
      # 保存に成功したら一覧画面へリダイレクト
      redirect_to recipes_path, notice: 'レシピを投稿しました。' 
    else
      # 保存に失敗したらフォームを再表示
      render :new, status: :unprocessable_entity
    end
  end
  def edit
    @recipe = Recipe.find(params[:id])
   end
 
   def update
     @recipe = Recipe.find(params[:id])
     if @recipe.update(recipe_params)
      redirect_to recipes_path, notice:
     else
      render :edit, status: :unprocessable_entity
     end
   end

   def show
    @recipe = Recipe.find(params[:id])
    end

  def destroy
    recipe = Recipe.find(params[:id])
    # 投稿者本人かチェック（セキュリティのため）
    if recipe.user_id == current_user&.id
      recipe.destroy
      redirect_to recipes_path, notice: "レシピを削除しました"
    else
      redirect_to recipes_path, alert: "権限がありません"
    end
  end

  private

  def check_owner
    @recipe = Recipe.find(params[:id])
    unless @recipe.user_id == (current_user&.id )
    redirect_to recipes_path, alert: "権限がありません"
  end
  end

   def recipe_params
    # DBカラム名（:content）に合わせて修正。以前の誤った :ingredients, :instructions を修正します。
    params.require(:recipe).permit(:title, :ingredients, :description, :content, :image) 
  end
end