CREATE PROCEDURE [Beta_usp_IU_OnboardProcessToAdpTxn]
-- =============================================
-- Author		: HARESH KYADA 
-- Create date	: 03/10/2023
-- Description	: store the associate ID of ADP(automatic Data Processding ) for consultants

-- =============================================
	@OfferAcceptedID int = 0	
	,@ApplicantID varchar(50) = NULL
	,@AssociateOID varchar(50) = NULL
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT

			IF(NOT EXISTS (SELECT 1 FROM OnboardProcessToAdpTxn WITH(NOLOCK) Where OfferAcceptedID = @OfferAcceptedID)) 
				BEGIN
					INSERT INTO OnboardProcessToAdpTxn
					(
						OfferAcceptedID
						,ApplicantID
						,AssociateOID
					)
					VALUES
					(
						@OfferAcceptedID
						,@ApplicantID
						,@AssociateOID
					)
					SET @ID = IDENT_CURRENT('OnboardProcessToAdpTxn')
				END
			SELECT @ID
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

