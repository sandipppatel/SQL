CREATE PROCEDURE [Beta_usp_IU_OnBoardJourneyTxn]
	-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2020
-- =============================================
@OnBorardJourneyTxnID INT=0
,@OfferAcceptedID INT=0
,@OnboardJourneyID INT=0
,@Comment VARCHAR(250)=NULL
,@UserID INT=0
,@CompanyID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF NOT EXISTS (SELECT 1
			FROM OnBoardJourneyTxn WITH (NOLOCK)
			WHERE OnboardJourneyID = @OnboardJourneyID AND OfferAcceptedID=@OfferAcceptedID)
				BEGIN
					INSERT INTO [dbo].OnBoardJourneyTxn (
						OfferAcceptedID
						,OnboardJourneyID
						,Comment
						,UserID
						,CreatedDate
						,CompanyID
						)
					VALUES (
						@OfferAcceptedID
						,@OnboardJourneyID
						,@Comment
						,@UserID
						,GETDATE()
						,@CompanyID 
						)

					SET @ID = IDENT_CURRENT('OnBoardJourneyTxn')				
			END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

