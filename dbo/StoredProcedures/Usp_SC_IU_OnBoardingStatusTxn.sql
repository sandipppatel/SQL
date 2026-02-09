
CREATE PROCEDURE[Usp_SC_IU_OnBoardingStatusTxn]
	-- =============================================
	-- Author		: Aravindhan
	-- Create date	: 22-Aug-2022
	-- Description	: Insert or update OnBoardingStatusTxn for individual by OfferAcceptedID	
	-- =============================================
	@OnBoardingStatusID INT = 0
	,@OfferAcceptedID INT = 0
	,@CreatedOrModifiedBy INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@CreatedOrModifiedBy <> 0
				AND @OnBoardingStatusID <> 0
				AND @OnBoardingStatusID IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM OnBoardingStatusTxn WITH (NOLOCK)
						WHERE OfferAcceptedID = @OfferAcceptedID
						)
					)
			BEGIN
				INSERT INTO [dbo].OnBoardingStatusTxn (
					OnBoardingStatusID
					,OfferAcceptedID
					,CreatedBy
					)
				VALUES (
					@OnBoardingStatusID
					,@OfferAcceptedID
					,@CreatedOrModifiedBy
					)

				SET @ID = @OfferAcceptedID
			END
			ELSE
			BEGIN
				UPDATE [dbo].OnBoardingStatusTxn
				SET OnBoardingStatusID = @OnBoardingStatusID
					,ModifiedBy = @CreatedOrModifiedBy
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

