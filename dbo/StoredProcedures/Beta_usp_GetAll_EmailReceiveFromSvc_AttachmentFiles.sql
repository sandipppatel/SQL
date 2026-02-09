CREATE PROCEDURE [Beta_usp_GetAll_EmailReceiveFromSvc_AttachmentFiles]  
-- =============================================  
-- Author: Sweta   
-- Create date : 28-12-2018  
-- Description : Get files For Recieved Email Attachment  
     --EXEC Beta_usp_GetAll_EmailReceiveFromSvc_AttachmentFiles 9999999,1  

/*----------------------------------------------------------------------------------------------------      
Update History :-      
----------------------------------------------------------------------------------------------------      
SrNo.   UpdatedDate			UpdatedBy                   Description      
1.		03 FEB 2024			Shailesh Desai				Added UserId in Select From FromEmail Table Based On FromEmailID
----------------------------------------------------------------------------------------------------*/      
-- =============================================  
@EmailReceiveFromSvcID int =0,  
@CompanyID tinyint=1  
AS         
         BEGIN TRY  
             SET NOCOUNT ON;  
      
				  Declare @UserID INT = 0;

				  SELECT @UserID = ISNULL(FEM.UserID,55) FROM EmailReceiveFromSvcMaster ERM WITH(NOLOCK)
				  Inner Join FromEmailMaster FEM WITH(NOLOCK) ON FEM.FromEmailID = ERM.FromEmailID
				  WHERE EmailReceiveFromSvcID = @EmailReceiveFromSvcID

				IF(@EmailReceiveFromSvcID <> 0)  
				BEGIN  
				 IF EXISTS(SELECT 1 From EmailReceiveFromSvcMaster WITH (NOLOCK) where EmailReceiveFromSvcID=@EmailReceiveFromSvcID  AND CompanyID = @CompanyID)           
				 BEGIN         
					SELECT EmailReceiveFromSvcAttachmentID,  
					  EmailReceiveFromSvcID,  
					  AttachmentName,  
					  AttachedDocument,  
					  DocumentExtension,  
					  DocumentType,  
					  CreatedModifiedDate,
					  @UserID AS UserID  
					 FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)  
					WHERE ESAT.EmailReceiveFromSvcID =@EmailReceiveFromSvcID  
					and CompanyID=@CompanyID  
					AND EmailReceiveFromSvcID=@EmailReceiveFromSvcID  
				END  
				ELSE        
				 BEGIN       
				  SELECT EmailReceiveFromSvcAttachmentID,  
				   EmailReceiveFromSvcID,  
				   AttachmentName,  
				   AttachedDocument,  
				   DocumentExtension,  
				   DocumentType,  
				   CreatedModifiedDate,
				   @UserID AS UserID 
				  FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)  
				 WHERE ESAT.EmailReceiveFromSvcID=@EmailReceiveFromSvcID  
				 AND EmailReceiveFromSvcID=@EmailReceiveFromSvcID  
			   END  
			 END  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;

GO

