CREATE PROCEDURE [Beta_usp_IU_RedeploymentConnectedStatusTxn]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 27/Jan/2023
-- Description	: Insert or update RedeploymentConnectedStatusTxn for individual by OfferAcceptedID

-- =============================================
@OfferAcceptedID INT = 0
,@RedeploymentConnectedStatusID INT = 0
,@CreatedOrModifiedBy INT = 0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (NOT EXISTS (SELECT 1 FROM RedeploymentConnectedStatusTxn WITH (NOLOCK)
								WHERE OfferAcceptedID = @OfferAcceptedID AND CompanyID=@CompanyID))
			BEGIN			
					INSERT INTO [dbo].RedeploymentConnectedStatusTxn(ConnectedStatusID,OfferAcceptedID,CreatedBy,CompanyID)
					VALUES (@RedeploymentConnectedStatusID,@OfferAcceptedID,@CreatedOrModifiedBy,@CompanyID)
					SET @ID = @OfferAcceptedID
				END
			ELSE
				BEGIN					
					UPDATE [dbo].RedeploymentConnectedStatusTxn
							SET ModifiedBy = @CreatedOrModifiedBy
							,ModifiedDate = DATEADD(day,-1,getdate())
							,ConnectedStatusID = @RedeploymentConnectedStatusID
							WHERE CompanyID=@CompanyID AND OfferAcceptedID = @OfferAcceptedID							
					
					SET @ID = @OfferAcceptedID
				END		

		

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

