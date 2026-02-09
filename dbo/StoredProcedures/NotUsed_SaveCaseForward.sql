CREATE PROCEDURE [NotUsed_SaveCaseForward]  
 @RequestID INT = 0,  
 @CreatedBy int,  
 @Reason nvarchar(max),  
 @Other nvarchar(max),  
 @To nvarchar(max),  
 @ToText nvarchar(max),  
 @CC nvarchar(max)  
AS  
BEGIN  
 BEGIN TRAN  
 BEGIN TRY  
  SET NOCOUNT ON;  
    
  
  DECLARE @companyId int  
  DECLARE @statusId int  
  SELECT @companyId = CompanyID   
   FROM [Request] WITH(NOLOCK)  
   INNER JOIN [RequestType] WITH(NOLOCK) ON [RequestType].RequestTypeID = [Request].RequestTypeID  
   WHERE [Request].RequestID = @RequestID  
  SELECT @statusId = MasterList.MasterListID  
   FROM MasterList  
   WHERE CompanyID = @companyId AND [Name] = 'Status' AND [Value] = 'Forward'  
  if(@statusId>0)  
   BEGIN  
    UPDATE [Request] SET   
     RejectedBy = @CreatedBy,   
     StatusID = @statusId,  
     RejectedOn = GETDATE(),  
     AssignedTo = @To,  
     AssignedToName = @ToText  
     WHERE [RequestID] = @RequestID  
  
    INSERT INTO [RequestForward] (RequestID, Reason, ReasonOther, [To], CC, CreatedBy, CreatedOn)  
     VALUES (@RequestID, @Reason, @Other, @ToText, @CC, @CreatedBy, GETDATE())  
    
   SELECT @@IDENTITY  
  END  
 else  
  BEGIN  
   select 0  
  END  
  
  COMMIT TRAN  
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
  
  RAISERROR ('NotUsed_SaveCaseForward: %d: %s', 16, 1, @error, @message);  
  
 END CATCH  
  
END

GO

