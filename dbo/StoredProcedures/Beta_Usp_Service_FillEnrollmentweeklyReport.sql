CREATE PROCEDURE [Beta_Usp_Service_FillEnrollmentweeklyReport]
/*
	Author:Sweta 
	Created On : 09/21/2021
	Decription : Return the List of candidates who filled the enrollment in that week
	Parameters : EXEC [Beta_Usp_Service_FillEnrollmentweeklyReport]
*/
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		DECLARE @StartDate DATETIME,@EndDate DATETIME

		SET @StartDate = DATEADD(DAY,-7,GETDATE())
		SET @EndDate = GETDATE();

		IF Object_id('tempdb..#CandidateList') IS NOT NULL
			BEGIN
				DROP TABLE #CandidateList
			END

		
		select DISTINCT 
		CM.CandidateID,
		CM.CandidateName ,
		eOTxn.EmploymentOATXNID,
		CreatedDate=(SELECT TOP 1 CreatedDate FROM EmploymentHealthInsurance EH WITH(NOLOCK) WHERE eOTxn.EmploymentOATXNID=EH.EmploymentOATXNID order by CreatedDate DESC),
		ModifiedDate=(SELECT TOP 1 ModifiedDate FROM EmploymentHealthInsurance EH WITH(NOLOCK) WHERE eOTxn.EmploymentOATXNID=EH.EmploymentOATXNID order by ModifiedDate DESC),	
		SS.SelectionID
		INTO #CandidateList
		FROM CandidateEnrollementConfirmationDocuments EHI WITH(NOLOCK)
		LEFT JOIN Selection SS WITH(NOLOCK)
				ON SS.SelectionID=EHI.SelectionID
		LEFT JOIN MultipleSelection MS WITH(NOLOCK) 
				ON MS.SelectionID=SS.SelectionID
					AND MS.ActionTaken=7
		LEFT JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
				ON oTxn.MultipleSelectionID=ms.MultipleSelectionID
			
		LEFT JOIN EmploymentOfferAcceptedTxn eOTxn WITH(NOLOCK) ON  eOTxn.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
		
			
			LEFT JOIN vw_CandidatebasicDetail CM WITH(NOLOCK)
				ON CM.CandidateID=SS.CandidateID
			LEFT JOIN RequirementMaster RM WITH(NOLOCK)
				ON RM.RequirementID=SS.RequirementID
			LEFT JOIN ClientMaster CLI WITH(NOLOCK)
				ON CLI.ClientID=RM.ClientID

			LEFT JOIN Employment E WITH(NOLOCK)
				ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID
			left JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
				ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
			LEFT OUTER JOIN (
						SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
							RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
							FROM EmploymentEnd
						) enddate ON enddate.EmploymentOATXNID = eoTxn.EmploymentOATXNID AND destrank=1				
			
			WHERE EHI.CreatedDate>=@StartDate
				AND EHI.CreatedDate<=@EndDate
			

			SELECT * FROM #CandidateList CL WITH(NOLOCK)
			ORDER BY CL.ModifiedDate,CL.CreatedDate DESC

			SELECT CECD.CandidateID,CECD.SelectionID,FileDocument,FileType,FileExtension,FileName,CECD.CreatedDate from CandidateEnrollementConfirmationDocuments CECD WITH(NOLOCK)
			INNER JOIN #CandidateList CL WITH(NOLOCK) ON CECD.CandidateID=CL.CandidateID AND CECD.SelectionID=CL.SelectionID
			
SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

