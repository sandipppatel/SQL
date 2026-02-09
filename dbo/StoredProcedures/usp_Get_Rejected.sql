
CREATE PROCEDURE [usp_Get_Rejected] 
/*
Author		:	Nehal
Created ON.	:	01/19/2015
Description :	Get Rejected Master data 
Parameter	:	exec [usp_Get_Rejected] 
					--Will provide you param soon   
*/
 @RejectedID INT = 0
 ,@SelectionID INT =0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		IF(@RejectedID <> 0)			
			BEGIN
				SELECT
					RM.RejectedID,
					RM.RejectedComment,
					RM.RejectedFromAction,
					RM.MultipleSelectionID,
					MS.ActionTaken,
					MS.ActionTakenDate,
					MS.UserID,
					MS.SelectionID
				FROM [dbo].RejectedMaster RM WITH (NOLOCK) 
					LEFT OUTER JOIN MultipleSelection MS WITH (NOLOCK) ON RM.MultipleSelectionID = MS.MultipleSelectionID
				WHERE RM.RejectedID = @RejectedID
			END

		ELSE IF (@SelectionID<>0)
			BEGIN
				SELECT					
					MS.MultipleSelectionID,
					MS.ActionTaken,
					MS.ActionTakenDate,
					MS.UserID,
					MS.SelectionID,
					CAT.ClientAccountTypeID
				FROM [dbo].Selection SS WITH (NOLOCK) 
					LEFT JOIN MultipleSelection MS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					LEFT JOIN RejectedMaster RM WITH (NOLOCK) ON RM.MultipleSelectionID = MS.MultipleSelectionID
					LEFT JOIN RequirementMaster RMM WITH (NOLOCK) ON RMM.RequirementID = SS.RequirementID
					LEFT JOIN ClientMaster CM WITH (NOLOCK) ON RMM.ClientID = CM.ClientID 
					LEFT JOIN ClientAccountType CAT  WITH (NOLOCK) ON CAT.ClientAccountTypeID = CM.ClientAccountTypeID
				WHERE MS.SelectionID = @SelectionID AND MS.ActionTaken=3
			END

	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

