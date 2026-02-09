CREATE PROCEDURE [Beta_usp_Get_WithdrawMaster] 
/*
Author		:	Haresh Kyada
Created ON.	:	11/28/2018
Description :	Get Withdraw Master data 
Parameter	:	exec [Beta_usp_Get_WithdrawMaster] 1,1,101010					
*/
 @CompanyID TINYINT=0
,@WithdrawID INT = 0
,@SelectionID INT=0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		IF(@WithdrawID <> 0)			
			BEGIN
				
				SELECT
					WM.WithdrawID,
					WM.WithdrawComment,
					WM.MultipleSelectionID,
					WM.ReasonID,
					MS.ActionTaken,
					MS.ActionTakenDate,
					MS.UserID,
					MS.SelectionID
					,S.CandidateID
					,S.RequirementID
				FROM [dbo].WithdrawMaster WM WITH (NOLOCK) 
					INNER JOIN MultipleSelection MS WITH (NOLOCK) ON WM.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				WHERE WM.WithdrawID = @WithdrawID
					AND WM.CompanyID=@CompanyID
			END
		ELSE
			BEGIN
				SELECT	S.CandidateID
					,S.RequirementID
					,S.SelectionID
				FROM Selection S  WITH (NOLOCK) 					
				WHERE S.SelectionID= @SelectionID
					AND S.CompanyID=@CompanyID				
			END
	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

