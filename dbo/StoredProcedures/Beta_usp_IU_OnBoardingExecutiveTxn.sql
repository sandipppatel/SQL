
CREATE PROCEDURE [Beta_usp_IU_OnBoardingExecutiveTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 02/11/2019
-- Description	: Insert or update OnBoardingExecutiveTxn for individual by OfferAcceptedID
-- [dbo].[Beta_usp_IU_OnBoardingExecutiveTxn] Value pass later
-- =============================================
@OfferAcceptedID INT = 0
,@UserID INT = 0
,@CreatedOrModifiedBy INT = 0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@CreatedOrModifiedBy > 0
				AND @UserID > 0
				AND @UserID IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM OnBoardingExecutiveTxn WITH (NOLOCK)
						WHERE OfferAcceptedID = @OfferAcceptedID AND CompanyID=@CompanyID
						)
					)
			BEGIN
				INSERT INTO [dbo].OnBoardingExecutiveTxn (
					UserID
					,OfferAcceptedID
					,CreatedBy
					,CompanyID
					)
				VALUES (
					@UserID
					,@OfferAcceptedID
					,@CreatedOrModifiedBy
					,@CompanyID
					)

				SET @ID = @OfferAcceptedID
			END
			ELSE
			BEGIN
				UPDATE [dbo].OnBoardingExecutiveTxn
				SET UserID = @UserID
					,ModifiedBy = @CreatedOrModifiedBy
					,ModifiedDate = GETDATE()
				WHERE OfferAcceptedID = @OfferAcceptedID AND CompanyID=@CompanyID

				SET @ID = @OfferAcceptedID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

