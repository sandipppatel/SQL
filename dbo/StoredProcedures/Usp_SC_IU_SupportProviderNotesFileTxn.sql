
  
CREATE PROCEDURE[Usp_SC_IU_SupportProviderNotesFileTxn]  
 -- =============================================  
 -- Author: Ravisha 
 -- Create date : 14-Oct-2024  
 -- Description : Insert or update SupportProviderNotesFile for individual   
 /*Parameters : Exec [Usp_SC_IU_SupportProviderNotesFileTxn]   
*/  
 -- =============================================  
 @SupportProviderNotesFileTxnID INT = 0  
 ,@SupportProviderNotesID INT = 0  
 ,@FileName VARCHAR(255) = ''  
 ,@FileType VARCHAR(255) = ''  
 ,@FileExtension VARCHAR(255) = ''  
 ,@FileContent VARBINARY(Max) = NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT  
  
  IF (  
    @FileName IS NOT NULL  
    OR @FileName <> ''  
    )  
  BEGIN  
   IF (@SupportProviderNotesID <> 0)  
     
   BEGIN  
    INSERT INTO SupportProviderNotesFileTxn(  
     SupportProviderNotesID  
     ,[FileName]  
     ,FileType  
     ,FileExtension  
     ,FileContent  
     ,IsActive  
     )  
    VALUES (  
     @SupportProviderNotesID  
     ,ISNULL(@FileName, '-')  
     ,ISNULL(@FileType, '-')  
     ,ISNULL(@FileExtension, '-')  
     ,@FileContent  
     ,1  
     )  
  
    SET @ID = IDENT_CURRENT('SupportProviderNotesFileTxn')  
   END  
   ELSE  
   BEGIN  
    UPDATE SupportProviderNotesFileTxn  
    SET [FileName] = ISNULL(@FileName, '-')  
     ,FileType = ISNULL(@FileType, '-')  
     ,FileExtension = ISNULL(@FileExtension, '-')  
     ,FileContent = @FileContent  
    WHERE SupportProviderNotesFileTxnID = @SupportProviderNotesFileTxnID  
  
    SET @ID = @SupportProviderNotesID  
   END  
     
   SELECT @ID AS SupportProviderNotesFileTxnID  
    
  END  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.uspErrorHandling  
 END CATCH;  
END

GO

