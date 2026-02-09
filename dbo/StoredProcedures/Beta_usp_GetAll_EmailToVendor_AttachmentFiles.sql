CREATE PROCEDURE [Beta_usp_GetAll_EmailToVendor_AttachmentFiles]
-- =============================================
-- Author: Sweta 
-- Create date	: 23-1-2019
-- Description	: Get files For vendor Email Attachment
				--EXEC Beta_usp_GetAll_EmailToVendor_AttachmentFiles 48235,1
-- =============================================
@EmailToVendorID int =0,
@CompanyID tinyint=1
AS
     
         BEGIN TRY
             SET NOCOUNT ON;
				
			 SELECT EmailToVendorAttachmentID,
					 EmailToVendorID,
					 AttachmentName,
					 AttachedDocument,
					 DocumentExtension,
					 DocumentType,
					 CreatedModifiedDate
					 
					 

                    FROM EmailToVendorAttachment EVTA WITH (NOLOCK)
				WHERE EVTA.EmailToVendorID=@EmailToVendorID
				and CompanyID=@CompanyID
				
			
	
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;

GO

