

CREATE PROCEDURE [Beta_usp_Outlook_Candidates_For_Interview]
--Author		: Haresh Kyada
--Created On	: 10/02/2020
--get the submisison and shortlist candidate for interview in outlook plugin 
@RequirementID INT  =null

AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--DECLARE @RequirementID INT= 47314
		SELECT S.CandidateID
			,ISNULL(ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL), cm.CompanyID) AS CandidateName			
		FROM Selection S WITH (NOLOCK)
			INNER JOIN SingleSelection SS WITH (NOLOCK) 
				ON ss.SelectionID = S.SelectionID
			LEFT JOIN(
			SELECT SelectionID,max(IntensityDetailID) AS IntensityDetailID 
				FROM IntensityDetailSelection WITH (NOLOCK) 
				GROUP BY SelectionID
			) as Reviews on Reviews.SelectionID=S.SelectionID
			LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK) 
				ON ins.IntensityDetailID=Reviews.IntensityDetailID				
			INNER JOIN MultipleSelection MS WITH (NOLOCK) 
				ON S.SelectionID = Ms.SelectionID AND Ms.ActionTaken=ss.ActionID
			INNER JOIN CandidateMaster CM WITH (NOLOCK) 
				ON S.CandidateID = CM.CandidateID
			INNER JOIN RequirementMaster RM WITH (NOLOCK) 
				ON S.RequirementID= RM.RequirementID
			INNER JOIN UserMaster UM WITH (NOLOCK) 
				ON um.UserID = Ms.UserID 
			--submisison table
			LEFT JOIN SubmissionTXN sTxn WITH (NOLOCK) 
				ON sTxn.MultipleSelectionID= MS.MultipleSelectionID
			LEFT JOIN SubmissionMaster SM WITH (NOLOCK) 
				ON SM.SubmissionID= sTxn.SubmissionID									
		WHERE S.CompanyID=1
			AND SS.ActionID=3
			AND MS.ActionTaken=3
			AND sm.SubmissionID IS NOT NULL AND ins.ResumeStatus IS NOT NULL   
			and sm.SubmissionStatus=2			
			AND S.RequirementID=@RequirementID
		union 
		SELECT S.CandidateID
			,ISNULL(ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL),cm.CandidateID) AS CandidateName			
		FROM Selection S WITH (NOLOCK)
			INNER JOIN SingleSelection SS WITH (NOLOCK) 
				ON ss.SelectionID = S.SelectionID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) 
				ON S.SelectionID = Ms.SelectionID
			INNER JOIN CandidateMaster CM WITH (NOLOCK) 
				ON S.CandidateID = CM.CandidateID
			INNER JOIN ShortlistedMaster SM WITH (NOLOCK) 
				ON SM.MultipleSelectionID= MS.MultipleSelectionID			
			
		WHERE S.CompanyID=1
			AND SS.ActionID = 4
			AND MS.ActionTaken=4
			AND S.RequirementID=@RequirementID

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

