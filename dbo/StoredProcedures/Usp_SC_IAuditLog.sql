    

	
CREATE PROCEDURE [dbo].[Usp_SC_IAuditLog]    
-- =============================================    
-- Author:  Suchit Khunt    
-- Create date: 11-04-2025    
-- Description: Add audit log    
-- =============================================    
@MemberTypeTableName AS NVARCHAR(150)    
, @MemberTypePrimaryKey AS INT    
, @LogLabel AS NVARCHAR(500)    
, @LogDescription AS NVARCHAR(MAX)    
, @LogTypeTableName AS NVARCHAR(150)    
, @LogTypePrimaryKey AS INT    
, @IpAddress AS NVARCHAR(30)    
, @BrowserInfo AS NVARCHAR(MAX)    
, @DeviceName AS NVARCHAR(100)    
, @UserID AS INT   
, @AuditModuleMasterID AS INT  
AS    
BEGIN    
 SET NOCOUNT ON;    
 BEGIN TRY    
    
  DECLARE @ID AS INT = 0;    
    
  INSERT INTO [dbo].[AuditLog] ([MemberTypeTableName]    
  , [MemberTypePrimaryKey]    
  , [LogLabel]    
  , [LogDescription]    
  , [LogTypeTableName]    
  , [LogTypePrimaryKey]    
  , [IpAddress]    
  , [BrowserInfo]    
  , [DeviceName]    
  , [CreatedDate]    
  , [CreatedBy]  
  , [AuditModuleMasterID])    
   VALUES (@MemberTypeTableName, @MemberTypePrimaryKey, @LogLabel, @LogDescription, @LogTypeTableName, @LogTypePrimaryKey, @IpAddress, @BrowserInfo, @DeviceName, GETDATE(), @UserID, @AuditModuleMasterID)    
    
  SET @ID = IDENT_CURRENT('AuditLog');  
  
  SELECT @ID;
 END TRY    
 BEGIN CATCH    
  EXEC uspErrorHandling;    
 END CATCH;    
 SET NOCOUNT OFF;    
END

GO

