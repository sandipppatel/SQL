
CREATE PROCEDURE [usp_IU_OnBoardingExecutiveTxn]
	-- =============================================
	-- Author		: SHAILESH DESAI
	-- Create date	: 07-SEP-2018
	-- Description	: Insert or update OnBoardingExecutiveTxn for individual by OfferAcceptedID
	-- [dbo].[usp_IU_OnBoardingExecutiveTxn] Value pass later
	-- =============================================
	@UserID INT = 0
	,@OfferAcceptedID INT = 0
	,@CreatedOrModifiedBy INT = 0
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
						WHERE OfferAcceptedID = @OfferAcceptedID
						)
					)
			BEGIN
				INSERT INTO [dbo].OnBoardingExecutiveTxn (
					UserID
					,OfferAcceptedID
					,CreatedBy
					)
				VALUES (
					@UserID
					,@OfferAcceptedID
					,@CreatedOrModifiedBy
					)

				SET @ID = @OfferAcceptedID
			END
			ELSE
			BEGIN
				UPDATE [dbo].OnBoardingExecutiveTxn
				SET UserID = @UserID
					,ModifiedBy = @CreatedOrModifiedBy
					,ModifiedDate = GETDATE()
				WHERE OfferAcceptedID = @OfferAcceptedID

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

