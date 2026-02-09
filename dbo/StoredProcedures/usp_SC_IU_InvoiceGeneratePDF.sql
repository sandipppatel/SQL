
CREATE PROCEDURE [usp_SC_IU_InvoiceGeneratePDF]  
-- =============================================  
-- Author  : Shailesh Desai  
-- Create date : 13-FEB-2025  
-- Description : Insert Invoice Generate PDF  
-- Parameters : Exec [usp_SC_IU_InvoiceGeneratePDF]  
-- =============================================  
-- Add the parameters for the stored procedure here    
 @ClientID int = 0 ,  
 @InvoiceNo varchar(50) = NULL,  
 @InvoiceDate varchar(300)  = NULL,  
 @InvoiceAmount numeric(18,2) = 0,  
 @CreatedBy INT = 0,  
 @AttachmentName varchar(300)  = NULL,  
 @AttachedDocument varbinary(max) = NULL,  
 @DocumentExtension varchar(10) = NULL,  
 @DocumentType varchar(255) = NULL,
 @CompanyID int = 0
  
AS  
BEGIN  
 BEGIN TRY  
 -- SET NOCOUNT ON added to prevent extra result sets from  
   
 SET NOCOUNT ON;  
 BEGIN TRANSACTION;    
      
    DECLARE @ID INT = 0;  
  
    INSERT INTO [dbo].[InvoicePDFGenerate]  
       (ClientID  
      ,InvoiceNo  
      ,InvoiceDate  
      ,InvoiceAmount  
      ,CreatedBy  
      ,CreatedDate
	  ,CompanyID)  
     VALUES  
       (@ClientID  
       ,@InvoiceNo  
       ,@InvoiceDate  
       ,@InvoiceAmount  
       ,@CreatedBy  
       ,GETDATE()
	   ,@CompanyID
       )      
      
    SET @ID = IDENT_CURRENT('InvoicePDFGenerate')   
  
    EXEC usp_IU_InvoiceGeneratePDFFile   
     @ID  
     ,@AttachmentName  
     ,@AttachedDocument  
     ,@DocumentExtension  
     ,@DocumentType  
  
 COMMIT TRANSACTION;     
   
 END TRY         
    BEGIN CATCH  
    IF @@TRANCOUNT > 0   
    BEGIN  
        ROLLBACK TRANSACTION;  
    END   
    EXEC dbo.uspErrorHandling   
  END CATCH;  
END  
  
/****** Object:  StoredProcedure [dbo].[usp_IU_ClientAmendment]    Script Date: 11/9/2017 1:44:23 AM ******/  
SET ANSI_NULLS ON

GO

