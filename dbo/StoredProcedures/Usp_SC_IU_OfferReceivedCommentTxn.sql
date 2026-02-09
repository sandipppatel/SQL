
CREATE PROCEDURE [Usp_SC_IU_OfferReceivedCommentTxn]
--================================================
--	Author		: Haresh Kyada
--	Created On	: 24 AUG 2022
--	Description	: Move to offer received Comment
--================================================		
@OfferReceivedID INT=0
,@Comment VARCHAR(2000)=NULL
,@UserID INT=0
,@CompanyID INT=1
AS
     BEGIN
         BEGIN TRY
			SET NOCOUNT ON;
			IF (@Comment IS NOT NULL AND @OfferReceivedID>0)
				BEGIN
					INSERT INTO OfferReceivedCommentTxn(Comments,OfferReceivedID,CreatedBy,CreatedDate,CompanyID)
					VALUES(@Comment,@OfferReceivedID,@UserID,GETDATE(),@CompanyID)
				END
             
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

