

CREATE PROCEDURE [Beta_Usp_Career_Get_CandidateResumeInfo] 
/*
Author		:	Apeksha Patel
Created ON.	:	14/03/2019
Description :	Candidate Master info for individual candidate-used for getting number in stages and candidateheader info in hr tab a
Parameter	:	exec [Beta_Usp_Career_Get_CandidateResumeInfo] @CandidateID=1
   exec [Beta_Usp_Career_Get_CandidateResumeInfo] @Email=N'shaileshdesai@rangam.com'
    exec [Beta_Usp_Career_Get_CandidateResumeInfo] @CandidateID=1, @Email=N'chowsonya@yahoo.com'
*/
 @CandidateID INT = 0,
 @Email VARCHAR(255)=NULL
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
		SELECT (
				SELECT  CM.CandidateID
					   ,CM.FirstName
					   ,CM.LastName
					   ,CM.MiddleName
					   ,CM.Prefix
					   ,CM.Email
					   ,CM.Relocation 
					   ,CM.Home 
					   ,CM.Mobile 
					   ,CM.Work 
					   ,CM.WorkExt AS 'Extension'
					   ,CM.Fax 
					   ,CM.OtherPhoneNumber 
					   ,CM.Password
					   ,CONVERT(VARCHAR,NULLIF(CM.Birthdate,'') ,101)  AS 'Birthdate' 
					   ,CONVERT(VARCHAR,NULLIF(CM.Birthdate,'') ,101)  AS 'HRBirthdate'  
					   ,CONVERT(VARCHAR,NULLIF(CM.ProfileUpdatedOn,'') ,101)  AS 'ProfileUpdated' 	   	   					  					  
					   ,ISNULL((SELECT cf.CandidateFlagID
									   ,cf.FlagID
									   ,cf.Comment
					  	FROM CandidateFlag cf WITH (NOLOCK)
					  		WHERE cf.CandidateID=CM.CandidateID	
					  		for xml PATH('CandidateFlagMetadata'), type
					   ),'') as 'CandidateFlags'
		   			   
				 for xml PATH('CandidateResumeInfo'), type	
				)		  						
		   FROM CandidateMaster CM WITH (NOLOCK)	 
			WHERE (
					(@CandidateID<>0 and CM.CandidateID=@CandidateID)
					OR
					(@Email<>'' AND @Email IS NOT NULL AND CM.Email=@Email)
				   )
	 

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

