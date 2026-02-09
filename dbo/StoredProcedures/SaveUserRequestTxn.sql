CREATE PROCEDURE [SaveUserRequestTxn]  
 @RequestID INT = 0,  
 @UserID int=0,  
 @ClientID int=0  
AS  
BEGIN  
 BEGIN TRAN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  DECLARE @ID INT=0  
  IF NOT EXISTS(select 1 FROM UserRequestTxn WHERE RequestID=@RequestID)  
   BEGIN  
    INSERT INTO UserRequestTxn(RequestID,UserID,ClientID)   
    VALUES (@RequestID, @UserID, @ClientID)  
    SET @ID = @@IDENTITY   
   END  
  COMMIT TRAN  
  
  SELECT @ID  
 END TRY  
    BEGIN CATCH  
  ROLLBACK TRAN  
  DECLARE @error INT, @message VARCHAR(4000);  
  SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE();  
  
  INSERT INTO [ErrorLog]  
      ([FileName]  
      ,[DateTime]  
      ,[ErrorMessage]  
      ,[UserID]  
      ,[ErrorType]  
      ,[TargetSite]  
      ,[LineNumber]  
      ,[MethodName]  
      ,[ProjectType])  
   VALUES  
      (ERROR_PROCEDURE()  
      ,GETDATE()  
      ,@message  
      ,null  
      ,@error  
      ,null  
      ,ERROR_LINE()  
      ,null  
      ,'SQL')  
  
  RAISERROR ('UserRequestTxn: %d: %s', 16, 1, @error, @message);  
  
 END CATCH  
  
END

GO

