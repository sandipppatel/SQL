CREATE PROCEDURE [Beta_usp_IU_TerminateProcessToAdpTxn]
-- =============================================
-- Author		: HARESH KYADA 
-- Create date	: 03/10/2023
-- Description	: termination detail of ADP(automatic Data Processding ) for consultants

-- =============================================
	@OfferAcceptedID int = 0	
	,@CreatedBy INT= NULL
	,@AssociateOID varchar(50) = NULL
	,@StatusID INT=NULL
	,@PositionID VARCHAR(50)=NULL

AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT

			IF(NOT EXISTS (SELECT 1 FROM TerminateProcessToAdpTxn WITH(NOLOCK) Where OfferAcceptedID = @OfferAcceptedID)) 
				BEGIN
					INSERT INTO TerminateProcessToAdpTxn
					(
						OfferAcceptedID
						,CreatedBy
						,CreatedDate
						,AssociateOID
						,StatusID
						,PositionID
					)
					VALUES
					(
						@OfferAcceptedID
						,@CreatedBy
						,GETDATE()
						,@AssociateOID
						,@StatusID
						,@PositionID
					)
					SET @ID = IDENT_CURRENT('TerminateProcessToAdpTxn')
				END
			ELSE
				BEGIN
					SELECT @ID=TerminateProcessToAdpTxnID FROM TerminateProcessToAdpTxn WITH(NOLOCK) WHERE OfferAcceptedID = @OfferAcceptedID 
				END
			SELECT @ID
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

