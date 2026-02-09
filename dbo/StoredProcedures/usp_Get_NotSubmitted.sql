CREATE PROCEDURE [usp_Get_NotSubmitted] 
/*
Author		:	Nehal
Created ON.	:	01/19/2015
Description :	Get Not Submitted master data 
Parameter	:	exec [usp_Get_NotSubmitted] 
					--Will provide you param soon   
*/
 @NotSubmittedID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		IF(@NotSubmittedID <> 0)			
			BEGIN
				SELECT
					NSM.NotSubmittedID,
					NSM.NotSubmittedComment,
					NSM.MultipleSelectionID,
					MS.ActionTaken,
					MS.ActionTakenDate,
					MS.UserID,
					MS.SelectionID
				FROM [dbo].NotSubmittedMaster NSM WITH (NOLOCK) 
					LEFT OUTER JOIN MultipleSelection MS WITH (NOLOCK) ON NSM.MultipleSelectionID = MS.MultipleSelectionID
				WHERE NSM.NotSubmittedID = @NotSubmittedID
			END

	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

