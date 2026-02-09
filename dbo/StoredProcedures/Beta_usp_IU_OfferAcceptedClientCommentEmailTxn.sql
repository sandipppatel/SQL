CREATE PROCEDURE [Beta_usp_IU_OfferAcceptedClientCommentEmailTxn]
-- =============================================
-- Author:	 Haresh Kyada
-- Create date: 25/01/2022
-- Description: send Client comment update email to Client contact person on requirement level
-- EXEC Beta_usp_IU_OfferAcceptedClientCommentEmailTxn 
-- =============================================
@CompanyID TINYINT = 0
,@EmialToCandidateID INT = 0
,@OfferAcceptedID int=0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

			INSERT INTO OfferAcceptedClientCommentEmailTxn(EmialToCandidateID,OfferAcceptedID,CompanyID,SendDate)
			VALUES(@EmialToCandidateID,@OfferAcceptedID,@CompanyID,GETDATE())

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

