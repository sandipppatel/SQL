
CREATE PROCEDURE [Beta_usp_Get_Candidate_ReviewInfo] 
--===============================================
	--Author		: Haresh Kyada
	--Created ON.	: 11/26/2018
	--Description :	Candidate Resume for individual candidate
	--Parameter	:	exec [Beta_usp_Get_Candidate_ReviewInfo] 3
   
--===============================================
 @CompanyID TINYINT=0
 ,@CandidateID INT=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
	SELECT CD.*	
	,RelocationCity=(SELECT STUFF((SELECT ','+cities.CityName+ISNULL('('+csm.StateShortName+')','') 
			FROM CandidateRelocation crec WITH (NOLOCK)
			LEFT OUTER JOIN CityMaster cities WITH (NOLOCK) 
				ON cities.CityID=crec.CityID
			LEFT OUTER JOIN StateMaster csm WITH (NOLOCK) 
				ON csm.StateID=cities.StateID
			WHERE crec.CandidateID=CD.CandidateID
			FOR XML PATH('')),1,1,''))
	,RelocationState=(SELECT STUFF((SELECT ','+csm.StateName
			FROM CandidateRelocation crec WITH (NOLOCK)
			INNER JOIN StateMaster csm WITH (NOLOCK) 
				ON csm.StateID=crec.StateID
			WHERE crec.CandidateID=CD.CandidateID AND crec.CityID IS  NULL
			FOR XML PATH('')),1,1,''))

	FROM Beta_vw_Candidate_All_Detail CD
		LEFT JOIN Beta_vw_Candidate_Flags Flags
			ON Flags.CandidateID=CD.CandidateID
		LEFT JOIN Beta_vw_HiredCandidateList hired
			ON hired.CandidateID=CD.CandidateID
	WHERE CD.CandidateID=@CandidateID and CD.CompanyID=@CompanyID
	
	
	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

