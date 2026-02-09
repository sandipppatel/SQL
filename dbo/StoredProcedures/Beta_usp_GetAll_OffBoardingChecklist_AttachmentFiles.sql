
CREATE PROCEDURE [Beta_usp_GetAll_OffBoardingChecklist_AttachmentFiles]
-- =============================================
-- Author: Sweta Rana
-- Create date	: 25-07-2019
-- Description	: Get files For OffBoard Checklist attachment
					--EXEC Beta_usp_GetAll_OffBoardingChecklist_AttachmentFiles 36,18,1
-- =============================================
@OffBoardChecklistAttachmentID INT =0,
@OffBoardingChecklistTxnID INT=0,
@CompanyID tinyint=1
AS
     
         BEGIN TRY
             SET NOCOUNT ON;
				
             IF(@OffBoardChecklistAttachmentID <> 0)
				BEGIN
					IF EXISTS(SELECT 1 From OffBoardingChecklistAttachment WITH (NOLOCK) where OffBoardChecklistAttachmentID=@OffBoardChecklistAttachmentID  AND CompanyID = @CompanyID)	
						
				 BEGIN
					
              SELECT OffBoardChecklistAttachmentID
				  ,OffBoardingChecklistTxnID
				  ,AttachmentName as FileName
				  ,AttachedDocument as FileContent
				  ,DocumentExtension as FileExtension
				  ,DocumentType as FileType
				  ,IsKT
				  ,CreatedModifiedDate
				  ,CompanyID
			  FROM OffBoardingChecklistAttachment WITH(NOLOCK)
			  WHERE OffBoardChecklistAttachmentID=@OffBoardChecklistAttachmentID
			  AND OffBoardingChecklistTxnID=@OffBoardingChecklistTxnID
			  AND CompanyID=@CompanyID                   
			END
	END
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;

GO

