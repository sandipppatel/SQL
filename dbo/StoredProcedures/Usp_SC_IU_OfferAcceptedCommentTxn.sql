
CREATE PROCEDURE [Usp_SC_IU_OfferAcceptedCommentTxn]  
--================================================  
-- Author  : Haresh Kyada  
-- Created On : 04 AUG 2022  
-- Description : Move to offer accepted  
--================================================    
@OfferAcceptedID INT=0  
,@Comment VARCHAR(2000)=NULL  
,@UserID INT=0  
,@CompanyID INT=1  
AS  
     BEGIN  
         BEGIN TRY  
   SET NOCOUNT ON;  
     
   --select user ID based on SA user  
   --DECLARE @SPUserID INT=0     
   --SELECT @SPUserID=UserID FROM UserMaster WITH(NOLOCK) WHERE UserEmail IN(SELECT UserEmail FROM TalentArbor.dbo.UserMaster WITH(NOLOCK) WHERE UserID=@UserID)  
  
  
   IF (@Comment IS NOT NULL AND @OfferAcceptedID>0)  
    BEGIN  
     INSERT INTO OfferAcceptedCommentTxn(Comments,OfferAcceptedID,CreatedBy,CreatedDate,CompanyID)  
     VALUES(@Comment,@OfferAcceptedID,@UserID,GETDATE(),@CompanyID)  
    END  
             SELECT 1;  
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO

