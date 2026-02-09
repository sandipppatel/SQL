  
  
CREATE PROCEDURE [Usp_AI_IU_SubmissionResume]  
 /*  
Author  : Nehal  
Created On : 01/06/2015  
Description : [Usp_IU_SubmissionResume]  
Parameters :  
   EXEC  [dbo].[Usp_IU_SubmissionResume]  
    //Will provide you param soon  
Change History ----------------------------------------------------------------------------        
SrNo.   Changed by        Changed Date       Desc.        
1       Sunil Jadhav      06-Dec-2024        Removed update SubmissionResume code only insertion is allowed now --Req From AI team         
      
*/  
 @ResumeID int = 0  
 ,@CandidateID INT = 0  
 ,@FileName varchar(300) = NULL  
 ,@FileExtension varchar(10) = NULL  
 ,@FileType varchar(255) = NULL  
 ,@FileContent varbinary(max)   
 ,@CreatedOrModifiedBy int = 0  
AS  
BEGIN  
 BEGIN TRY  
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  SET NOCOUNT ON  
  DECLARE @ID INT=0  
  DECLARE @companyID INT =0

 IF (@ResumeID = 0)  
  BEGIN  
   SELECT @ResumeID = ResumeID  
   FROM SubmissionResume  WITH(NOLOCK)  
   WHERE CandidateID = @CandidateID  
  END  
  
   IF (@CandidateID <> 0 or @CandidateID IS NOT NULL)  
  BEGIN 
  SET @companyID=(SELECT companyID From CandidateMaster WITH(NOLOCK) WHERE CandidateID = @CandidateID )
  END 
    
    INSERT INTO [dbo].SubmissionResume   
    (       
     CandidateID,  
     [FileName],  
     FileExtension,  
     FileType,  
     FileContent,  
     CreatedBy,  
     CreatedDate,  
     ModifiedBy,  
     ModifiedDate  ,
	 CompanyID
    )  
    VALUES  
    (  
     @CandidateID,  
     Replace(@FileName,',',''),  
     @FileExtension,  
     @FileType,  
     @FileContent,  
     @CreatedOrModifiedBy,  
     GETDATE(),  
     @CreatedOrModifiedBy,  
     GETDATE()  
	 ,@companyID
    )  
  
     
  
  SET NOCOUNT OFF  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

