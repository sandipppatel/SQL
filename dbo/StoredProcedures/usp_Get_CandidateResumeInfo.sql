




CREATE PROCEDURE [usp_Get_CandidateResumeInfo] 
/*
Author		:	Nikita
Created ON.	:	27/11/2015
Description :	Candidate Master info for individual candidate-used for getting number in stages and candidateheader info in hr tab a
Parameter	:	exec [usp_Get_CandidateResumeInfo] @CandidateID=1
   exec [usp_Get_CandidateResumeInfo] @Email=N'chowsonya@yahoo.com'
    exec [usp_Get_CandidateResumeInfo] @CandidateID=1, @Email=N'chowsonya@yahoo.com'
*/
 @CandidateID INT = 0,
 @Email VARCHAR(255)=NULL
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
		Select (
				Select  cand.CandidateID
					   ,cand.FirstName
					   ,cand.LastName
					   ,cand.MiddleName
					   ,cand.Prefix
					   --,cand.SSN
					   ,cand.Email
					   ,cand.Relocation 
					   ,cand.Home 
					   ,cand.Mobile 
					   ,cand.Work 
					   ,cand.WorkExt as 'Extension'
					   ,cand.Fax 
					   ,cand.OtherPhoneNumber 
					   ,cand.Password
					   ,CONVERT(varchar,NULLIF(cand.Birthdate,'') ,101)  as 'Birthdate' 
					   ,CONVERT(varchar,NULLIF(cand.Birthdate,'') ,101)  as 'HRBirthdate'  
					   ,CONVERT(varchar,NULLIF(cand.ProfileUpdatedOn,'') ,101)  as 'ProfileUpdated' 	   	   					  					  
					   ,isnull((select cf.CandidateFlagID
									   ,cf.FlagID
									   ,cf.Comment
					  	from CandidateFlag cf with (nolock)
					  		where cf.CandidateID=cand.CandidateID	
					  		for xml PATH('CandidateFlagMetadata'), type
					   ),'') as 'CandidateFlags'
		   			   
				 for xml PATH('CandidateResumeInfo'), type	
				)		  						
		   from CandidateMaster cand with (nolock)	 
			where (
					(@CandidateID<>0 and cand.CandidateID=@CandidateID)
					OR
					(@Email<>'' AND @Email IS NOT NULL AND cand.Email=@Email)
				   )
	 

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

