CREATE PROCEDURE [Beta_usp_IU_APILog]  
-- =============================================  
-- Author :Kruti Tur  
-- Create date : 21-Mar-2024  
-- EXEC Beta_usp_IU_APILog ['','','','','',1]  
-- =============================================  
@APILogID bigint,  
@AuthToken INT=0,  
@APIMessage NVARCHAR(250)= NULL,  
@APIStatus NVARCHAR(50)= NULL,  
@CreatedOn DATETIME =NULL,  
@ModuleName NVARCHAR(255),  
@APIName DATETIME =NULL,  
@CompanyID INT =0,  
@RequestJson NVARCHAR(MAX),  
@ResponseJson NVARCHAR(MAX),  
@IsError BIT,  
@ClientKey NVARCHAR(255)= NULL  
  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  DECLARE @ID INT  
    INSERT INTO [dbo].APILog(APIMessage,APIStatus,CreatedOn,ModuleName,APIName,CompanyID,RequestJson,ResponseJson,IsError,ClientKey)  
    VALUES(@APIMessage,@APIStatus,@CreatedOn,@ModuleName,@APIName,@CompanyID,@RequestJson,@ResponseJson,@IsError,@ClientKey)  
    SET @ID = IDENT_CURRENT('TokenManagerTxn')  
    SELECT 1  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
  SELECT 0;  
 END CATCH;  
END

GO

