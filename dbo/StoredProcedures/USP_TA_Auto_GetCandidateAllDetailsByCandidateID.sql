

CREATE PROCEDURE [USP_TA_Auto_GetCandidateAllDetailsByCandidateID]
--===========================================================    
--Author  : Abhishek Dhoriya    
--Updated On : 01/01/2025   
--Description : Get Candidate All Details From CandidateMaster Table by passing CandidateID    
--Parameters : Exec [USP_TA_Auto_GetCandidateAllDetailsByCandidateID] '1319321'    
--===========================================================    
/*----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.      UpdatedDate              UpdatedBy                   Description  
1.         01-01-2025               Abhishek                    Created the Procedure For automation requriment  
----------------------------------------------------------------------------------------------------  
*/ 
@CandidateID NVARCHAR(MAX) = ''
AS
 BEGIN
	SELECT 
		CandidateID,
		ISNULL(Prefix,'') AS Prefix,
		ISNULL(FirstName,'') AS FirstName,
		ISNULL(MiddleName,'') AS MiddleName,
		ISNULL(LastName,'') AS LastName,
		ISNULL(Birthdate,'')AS Birthdate,
		ISNULL(Email,'') AS Email,
		ISNULL(AdditionalInfo,'') AS AdditionalInfo,
		ISNULL(Fax,'') AS Fax, 
		ISNULL(Mobile,'') AS Mobile,
		ISNULL(OtherPhoneNumber,'') AS OtherPhoneNumber 
	FROM CandidateMaster WITH (NOLOCK)
	WHERE CandidateID = @CandidateID
 END

GO

