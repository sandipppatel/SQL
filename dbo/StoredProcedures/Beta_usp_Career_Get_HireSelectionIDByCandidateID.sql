

CREATE PROCEDURE [Beta_usp_Career_Get_HireSelectionIDByCandidateID]
/*
Author		:	Shailesh Desai
Created ON.	:	25-01-2021
Description :	Get Hire SelectionID By CandidateID
Parameter	:	exec [Beta_usp_Career_Get_HireSelectionIDByCandidateID]				
*/
@CandidateID INT = 0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		--SELECT SelectionID FROM Selection WITH(NOLOCK) 
		--	WHERE CandidateID=@CandidateID

			SELECT TOP 1  S.SelectionID
				FROM CandidateMaster CM WITH (NOLOCK) 
					INNER JOIN Selection S WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
					INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = Ms.MultipleSelectionID
					INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
					INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.selectionID = s.selectionID
														  AND SS.actionid = Ms.ActionTaken
					LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID					
				WHERE Ms.ActionTaken = 7
					 AND SS.Actionid = 7
					 AND CM.CandidateID = @CandidateID
					 AND OAM.HiringStatusID = 2;
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

