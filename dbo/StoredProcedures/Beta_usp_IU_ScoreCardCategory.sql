

CREATE PROCEDURE [Beta_usp_IU_ScoreCardCategory]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update ScoreCardCategory  
/* 
	Parameters	: Exec [Usp_IU_ScoreCardCategory] 
					@ScoreCardCategoryID INT=0	
					,@ClientID int = 0
					,@SCCategory VARCHAR(100) = ''
					,@SCCDescription VARCHAR(max) =''
*/
-- =============================================
	@ScoreCardCategoryID INT=0	
	,@ClientID int = 0
	,@SCCategory VARCHAR(100) = ''
	,@SCCDescription VARCHAR(max) =''
	,@SCCalculation VARCHAR(max) = ''
	,@SCGoals numeric(5,2) = 0
	,@SCPoints numeric(5,2) = 0
	,@ScoreCardCalculationID int = 0
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (@ScoreCardCategoryID=0 OR
				NOT EXISTS (
					SELECT 1
					FROM ScoreCardCategory WITH (NOLOCK)
					WHERE ScoreCardCategoryID = @ScoreCardCategoryID
					)
				)
			BEGIN
				INSERT INTO [dbo].ScoreCardCategory (
				ClientID
				,SCCategory
				,SCCDescription
				,CompanyID 
				)
			VALUES (
				@ClientID
				,RTRIM(LTRIM(@SCCategory))
				,RTRIM(LTRIM(@SCCDescription))
				,@CompanyID 
				)
				SET @ID = IDENT_CURRENT('ScoreCardCategory')
			END
		ELSE
			BEGIN
				UPDATE [dbo].ScoreCardCategory
				SET ClientID = @ClientID
				   ,SCCategory=RTRIM(LTRIM(@SCCategory))
				   ,SCCDescription = RTRIM(LTRIM(@SCCDescription))
				   ,CompanyID=@CompanyID
				WHERE ScoreCardCategoryID = @ScoreCardCategoryID

					SET @ID = @ScoreCardCategoryID
			END


			IF @ID IS NOT NULL AND @ID <> 0
				BEGIN
					EXEC Beta_usp_IU_ScoreCardCalculation 
									  @ID
									 ,@SCCalculation
									 ,@SCGoals
									 ,@SCPoints
									 ,@ScoreCardCalculationID
									 ,@CompanyID	
				END

		SELECT @ID

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

