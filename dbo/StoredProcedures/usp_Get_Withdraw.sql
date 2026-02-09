CREATE PROCEDURE [usp_Get_Withdraw] 
/*
Author		:	Nehal
Created ON.	:	01/19/2015
Description :	Get Withdraw Master data 
Parameter	:	exec [usp_Get_Withdraw] 
					--Will provide you param soon   
*/
 @WithdrawID INT = 0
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
					MS.ActionTaken,
					MS.ActionTakenDate,
					MS.UserID,
					MS.SelectionID
				FROM [dbo].WithdrawMaster WM WITH (NOLOCK) 
					LEFT OUTER JOIN MultipleSelection MS WITH (NOLOCK) ON WM.MultipleSelectionID = MS.MultipleSelectionID
				WHERE WM.WithdrawID = @WithdrawID
			END

	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

