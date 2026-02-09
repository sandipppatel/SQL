
CREATE PROCEDURE [usp_Get_ContractorTerminationRequest]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 01/05/2018
	-- Description	: Get the Contractor Termination Request
	--Parameters	: Exec [Usp_Get_ContractorTerminationRequest] @EmploymentOATXNID=1	
	-- =============================================
	@EmploymentOATXNID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			SELECT	top 1			
				eTXN.EmploymentOATXNID
				,CM.CandidateName
				,CM.FirstName AS CandidateFirstName
				,CM.LastName AS CandidateLastName
				,RM.RequirementID
				,RM.RequirementCode
				,client.ClientName
				,CTR.ContractorTerminationRequestID
				,WorkOrder =CASE WHEN CTR.WorkOrder IS NULL THEN	
							RM.RequirementCode
						ELSE 
							CTR.WorkOrder
					END 
				,OriginalAssignmentEndDate=CASE WHEN  CTR.OriginalAssignmentEndDate IS NULL THEN
							rm.RequirementCloseTentativeDate
						ELSE
							CTR.OriginalAssignmentEndDate
					END 
				,ActualAssignmentEndDate=CASE WHEN CTR.ActualAssignmentEndDate IS NULL THEN
							enddate.EEDate
						ELSE
							CTR.ActualAssignmentEndDate
					END 				
				,CTR.ReasonforTermination
				,CTR.IsCandidateNotified
				,CTR.NotifyDate
				,CTR.IsItemsReturned
				,CTR.Notes
			FROM EmploymentOfferAcceptedTXN eTXN WITH(NOLOCK)
			LEFT JOIN ContractorTerminationRequest CTR WITH(NOLOCK)
				ON  CTR.EmploymentOATXNID=eTXN.EmploymentOATXNID			
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
				ON OAT.OfferAcceptedTXNID=eTXN.OfferAcceptedTXNID
			INNER JOIN MultipleSelection MS WITH(NOLOCK)
				ON MS.MultipleSelectionID=OAT.MultipleSelectionID
			INNER JOIN Selection S WITH(NOLOCK)
				ON  MS.SelectionID=s.SelectionID
			INNER JOIN vw_CandidateBasicDetail CM WITH(NOLOCK)
				ON  CM.CandidateID=S.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON  RM.RequirementID=S.RequirementID
			INNER JOIN ClientMaster client WITH(NOLOCK)
				ON client.ClientID=RM.ClientID
			LEFT OUTER JOIN (
							SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate
							 FROM EmploymentEnd ED WITH(NOLOCK) 
								where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
															Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
								Group by ED.EmploymentOATXNID 
					) enddate ON enddate.EmploymentOATXNID = eTXN.EmploymentOATXNID
			WHERE eTXN.EmploymentOATXNID=@EmploymentOATXNID
			order by CTR.ContractorTerminationRequestID desc
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

