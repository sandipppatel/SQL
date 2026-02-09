CREATE PROCEDURE [Usp_Generate_LoginToken]  
  
-- =============================================  
-- Author:  Vaibhavi Raval  
-- Create date: 2 Mar 2023  
-- Description: To create request for auto login  
-- =============================================  
 -- Add the parameters for the stored procedure here  
 @TableName   VARCHAR(200) = NULL,  
 @Token    UNIQUEIDENTIFIER = NULL,  
 @ExpiryDate   DATETIME = NULL,  
 @FromPlatformId  INT = 0,  
 @ToPlatformId  INT = 0,  
 @IdentityKey  VARCHAR(512) = NULL      
AS  
BEGIN  
 -- SET NOCOUNT ON added to prevent extra result sets from  
 -- interfering with SELECT statements.  
 SET NOCOUNT ON;  
  
    -- Insert statements for procedure here  
 BEGIN TRY  
  DECLARE @ID INT = 0  
  
  IF @Token IS NOT NULL AND NOT EXISTS(SELECT 1 FROM LoginToken WITH(NOLOCK) WHERE Token = @Token AND ExpiryDate IS NULL)  
  BEGIN  
   INSERT INTO LoginToken   
   (  
    TableName  
    ,Token  
    ,CreatedDate  
    ,ExpiryDate  
    ,FromPlatformId  
    ,ToPlatformId  
    ,IdentityKey  
   )  
   VALUES  
   (  
    @TableName  
    ,@Token  
    ,GETDATE()  
    ,NULL  
    ,@FromPlatformId  
    ,@ToPlatformId  
    ,@IdentityKey  
   )  
  
   SET @ID = 1;  
  END  
  
  SELECT @ID AS 'Result'  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling;  
 END CATCH  
  
 SET NOCOUNT OFF;  
END

GO

