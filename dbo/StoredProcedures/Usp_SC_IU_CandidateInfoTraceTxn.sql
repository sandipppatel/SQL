
CREATE PROCEDURE[Usp_SC_IU_CandidateInfoTraceTxn]     
/*  
Author  : Kunal Adhikari  
Created On : 21/08/2023  
Description : To Maintain CandidateLogs  
Parameters :  
   EXEC  [dbo].[Usp_IU_CandidateInfoTraceTxn]    
    //Will provide you param soon 
----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.                        UpdatedDate                    UpdatedBy                     Description  
  
*/            
  
@Candidateid INT      =0,  
@SourceComment          VARCHAR(100)           = NULL,  
@Userid INT            =0   
AS  
BEGIN  
 BEGIN TRY  
 IF @Candidateid=0  
 BEGIN  
  INSERT INTO CandidateInfoTracetxn(Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,CreatedBy,CreatedDate,SourceComment,OtherCandidateSource)  
  SELECT top 1 Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,CreatedBy,CreatedDate,@SourceComment,OtherCandidateSource   
  FROM CandidateMaster WITH(NOLOCK)   
  ORDER by 1 DESC   
 END  
 ELSE   
 BEGIN  
  INSERT INTO CandidateInfoTracetxn(Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,ModifiedBy,ModifiedDate,sourcecomment,OtherCandidateSource)  
  SELECT top 1 Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,@Userid,GETDATE(),@SourceComment,OtherCandidateSource    
  FROM Candidatemaster WITH(NOLOCK)  
  WHERE CandidateID = @CandidateID;  
 END  
 END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
             ROLLBACK TRAN;  
         END CATCH;  
  
END

GO

