
  
CREATE PROCEDURE [dbo].[Usp_IU_QBTimesheetApproved]  
 -- =============================================  
 -- Author  : Shailesh Desai  
 -- Create date : 16-08-2017  
 -- Description : Insert or update Timesheet Approved or Not   
 -- Parameters : Exec [Usp_IU_QBTimesheetApproved]  
 -- =============================================  
 @QBTimesheetApprovedTxnID INT = 0,  
 @QBTimesheetID INT = 0,  
 @IsApproved Bit = 1,  
 @ApprovedBy INT = 0,
 @CompanyID INT = 1
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT = 0   
  
   IF  @QBTimesheetApprovedTxnID IS NOT NULL OR @QBTimesheetApprovedTxnID > 0   
   BEGIN  
   
    IF ( NOT EXISTS ( SELECT 1 FROM QBTimesheetApprovedTxn WITH (NOLOCK)  
      WHERE  QBTimesheetID = @QBTimesheetID AND IsApproved = @IsApproved  
      ))  
     BEGIN  
         INSERT INTO [dbo].[QBTimesheetApprovedTxn]  
          ([QBTimesheetID]  
          ,[IsApproved]  
          ,[ApprovedBy]  
          ,[ApprovedDate]  
		  ,CompanyID
           )  
           VALUES  
          (@QBTimesheetID  
          ,@IsApproved  
          ,@ApprovedBy            
          ,GETDATE()
		  ,@CompanyID)  
  
      SET @ID = IDENT_CURRENT('QBTimesheetApprovedTxn')  
  
     END  
   ELSE  
     BEGIN  
      
      UPDATE [dbo].[QBTimesheetApprovedTxn]  
         SET [QBTimesheetID] = @QBTimesheetID  
        ,[IsApproved] =    @IsApproved  
        ,[ApprovedBy] =   @ApprovedBy        
        ,[ApprovedDate] = GETDATE()  
      WHERE  QBTimesheetID = @QBTimesheetID  
  
      SELECT @ID = [QBTimesheetApprovedTxnID] FROM  [dbo].[QBTimesheetApprovedTxn]   
      WHERE  QBTimesheetID = @QBTimesheetID  AND IsApproved = @IsApproved  
  
     END  
    
   END     
  
  SELECT @ID  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

