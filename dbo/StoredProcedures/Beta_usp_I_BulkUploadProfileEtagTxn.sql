  
CREATE PROCEDURE [Beta_usp_I_BulkUploadProfileEtagTxn]   
/*  
Author  : Bhavesh Rabari  
Created ON. : 06-May-2024  
Description : Insert Etag id for profiles created/uploaded to Amazon S3 Bucket, so we can track profiles later using ETag ID  
Parameter : exec [Beta_usp_I_BulkUploadProfileEtagTxn]  @ETagId = '1231dsf3',  
    @UserID = 1,@CompanyID=1   
      
*/  
(  
  
@ETagId varchar(250) = null,  
@UserID INT=0,  
@CompanyID TINYINT= 0  
)  
AS  
  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON   
 DECLARE @ID INT;  
   INSERT INTO [dbo].[BulkUploadProfileEtagTxn]  
      (  
      ETagId  
    ,UserID  
    ,CreatedDate  
    ,CompanyID  
    )  
   VALUES   
   (  
   @ETagId,  
   @UserID,  
      GETDATE(),  
      @CompanyID  
      )   
 SET @ID = IDENT_CURRENT('BulkUploadProfileEtagTxn')        
   SELECT @ID;  
  
 SET NOCOUNT OFF  
  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
 SELECT 0;  
  END CATCH;  
END

GO

