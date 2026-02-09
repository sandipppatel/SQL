CREATE PROCEDURE [Beta_usp_I_APIResponseLog]   
/*  
Author  : Shailesh Desai  
Created ON. : 02-APR-2024  
Description : Insert AI log into APIResponseLogTxn  
Parameter : exec [Beta_usp_IU_Candidate_Flag]  @CandidateID = 0,  
    @FlagIDs = NULL,   
      
*/  
(  
  
@ResponseCode varchar(250) = null,  
@ResponseResult Varchar(MAX)='',  
@CandidateID INT = 0,  
@RequestSentOn datetime = null,  
@RequestReceivedOn datetime = null,   
@Usage varchar(250) = null,  
@CreatedBy INT=0,  
@CompanyID TINYINT= 0  
)  
AS  
  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON   
   
   INSERT INTO [dbo].[APIResponseLogTxn]  
      (ResponseCode  
    ,ResponseResult  
    ,CandidateID  
    ,RequestSentOn  
    ,RequestReceivedOn  
    ,Usage  
    ,CreatedBy  
    ,CreatedDate  
    ,CompanyID)  
   VALUES (@ResponseCode,  
      @ResponseResult,  
      @CandidateID,        
      @RequestSentOn,  
      @RequestReceivedOn,  
      @Usage,  
      @CreatedBy,  
      GETDATE(),  
      @CompanyID  
      )   
         
    SELECT 1 AS SUCCESS  
  
 SET NOCOUNT OFF  
  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
 SELECT 0 AS SUCCESS  
  END CATCH;  
END

GO

