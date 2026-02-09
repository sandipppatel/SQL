CREATE PROCEDURE [SaveMasterList]  
 @CompanyID INT,  
 @ID INT = 0,  
 @Value varchar(100),  
 @SortOrder int,  
 @IsActive bit,  
 @CreatedBy int,  
 @For varchar(50),  
 @EntryTypeID smallint,  
 @Code varchar(20)='',  
 @IsDefaultSelected bit = NULL  
 ,@SubCode varchar(100)=''  
 ,@DisplayName varchar(250)=''  
AS  
BEGIN  
  
 BEGIN TRAN  
 BEGIN TRY  
  -- SET NOCOUNT ON added to prevent extra result sets from  
  -- interfering with SELECT statements.  
  SET NOCOUNT ON;  
  
  IF(@ID = 0)  
  Begin  
  
   INSERT INTO [CM_MasterList]  
       ([Name]  
       ,[Value]  
       ,[SortOrder]  
       ,IsActive  
       ,[CreatedBy]  
       ,[CreatedOn]  
       ,[EntryTypeID]  
       ,[CompanyID]  
       ,Code  
       ,IsDefaultSelected  
       ,SubCode  
       ,DisplayName)  
    VALUES  
       (@For  
       ,@Value  
       ,@SortOrder  
       ,@IsActive  
       ,@CreatedBy  
       ,GETDATE()  
       ,@EntryTypeID  
       ,@CompanyID  
       ,@Code  
       ,@IsDefaultSelected  
       ,@SubCode  
       ,@DisplayName)  
   SELECT @@IDENTITY  
  End  
  Else  
  Begin  
   UPDATE [CM_MasterList]  
      SET [Value] = @Value  
      ,[SortOrder] = @SortOrder  
      ,[IsActive] = @IsActive  
      ,[UpdatedBy] = @CreatedBy  
      ,[UpdatedOn] = GETDATE()  
      ,[EntryTypeID] = @EntryTypeID  
      ,Code = @Code  
      ,IsDefaultSelected = @IsDefaultSelected  
      ,SubCode=@SubCode  
      ,DisplayName=@DisplayName  
    WHERE MasterListID = @ID AND [Name] = @For  
    SELECT @ID  
  End  
  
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
  
  RAISERROR ('SC_CM_SaveMasterList: %d: %s', 16, 1, @error, @message);  
  
 END CATCH  
  
END

GO

