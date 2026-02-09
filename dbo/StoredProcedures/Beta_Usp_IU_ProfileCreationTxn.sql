CREATE PROCEDURE [dbo].[Beta_Usp_IU_ProfileCreationTxn]  
-- =============================================  
-- Author  : Sweta Rana  
-- Create date : 23 Jan 2023  
-- Description : Track the Profiles creation with diffrent status when Bulk Import  
-- Status 0 : Profile Not yet created  
/* Update History    
Sr.  UpdatedOn  UpdatedBy  Desc    
1  13/Dec/2023  Shailesh Desai Add Bucket Filet ID in Table  
*/   
-- =============================================  
   @EmailReceiveFromSVCAttachmentID int =0,  
   @CandidateID INT=0,  
   @ProfileStatus INT=0,  
   @BucketFileID varchar(250)=null,
   @PortalNameID INT = 10
AS  
BEGIN  
 BEGIN TRY  
 SET NOCOUNT ON;  
  
  
 DECLARE @ID INT  
 IF @EmailReceiveFromSVCAttachmentID<>0  
 BEGIN  
  IF EXISTS (SELECT 1 FROM EmailReceiveFromSvcAttachment with (nolock)  
    where EmailReceiveFromSvcAttachmentID=@EmailReceiveFromSVCAttachmentID)  
   BEGIN  
  
    IF NOT EXISTS(SELECT 1 from CreatedProfilesTxn WHERE  EmailReceiveFromSVCAttachmentID=@EmailReceiveFromSVCAttachmentID)  
    BEGIN   
     insert into CreatedProfilesTxn(EmailReceiveFromSVCAttachmentID,CandidateID,CreatedStatus,CreatedDate,ModifiedDate,BucketFileID,PortalNameID)  
     values(@EmailReceiveFromSVCAttachmentID,0,0,GETDATE(),NULL,@BucketFileID,@PortalNameID)  
  
     SET @ID = IDENT_CURRENT('CreatedProfilesTxn')  
      
    END  
    ELSE  
     BEGIN  
      UPDATE  CreatedProfilesTxn SET CandidateID = @CandidateID , CreatedStatus=@ProfileStatus,ModifiedDate=GETDATE(),BucketFileID =@BucketFileID  
	  ,PortalNameID = @PortalNameID
      WHERE EmailReceiveFromSVCAttachmentID=@EmailReceiveFromSvcAttachmentID  
  
      SET @ID=(SELECT CreateProfilesTxnID FROM CreatedProfilesTxn WHERE EmailReceiveFromSVCAttachmentID=@EmailReceiveFromSvcAttachmentID)  
     END  
   END  
 END  
  
 SELECT @ID  
       
 END TRY         
    BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
  END CATCH;  
END

GO

