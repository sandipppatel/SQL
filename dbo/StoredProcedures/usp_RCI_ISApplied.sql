


CREATE PROCEDURE [usp_RCI_ISApplied]
--================================================
--	Author		: Haresh
--	Created On	: 06/05/2016
--	Description	: [usp_RCI_ISApplied]
/*
	Parameters	:exec usp_RCI_ISApplied 			
*/
--================================================
	 @ID int=0
	,@RequirementID INT=0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		
		select SelectionID from Selection with(nolock) where RequirementID=@RequirementID and CandidateID=@ID

					
		
SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		SELECT 0;
	END CATCH;
END

GO

