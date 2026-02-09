



CREATE PROCEDURE [USP_TA_Auto_GetSelectionCountByCandidateIDAndRequirementID]
--===========================================================    
--Author  : Abhishek Dhoriya    
--Updated On : 01/24/2025   
--Description : Get Selection Count From Selection Table by passing CandidateID  And RequirementID  
--Parameters : Exec [USP_TA_Auto_GetSelectionCountByCandidateIDAndRequirementID] '1320874'  , '53677'  
--===========================================================    
/*----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.      UpdatedDate              UpdatedBy                   Description  
1.         01/24/2025               Abhishek                    Created the Procedure For automation requriment  
----------------------------------------------------------------------------------------------------  
*/ 
@CandidateID NVARCHAR(MAX) = '',
@RequirementID NVARCHAR(MAX) = ''
AS
 BEGIN
	SELECT 
		--*
		COUNT (*) As TotalCount,
		ISNULL(SelectionID,'') AS SelectionID
	FROM Selection WITH (NOLOCK)
	
	WHERE CandidateID = @CandidateID 
	AND RequirementID = @RequirementID
	GROUP BY SelectionID
 END

GO

