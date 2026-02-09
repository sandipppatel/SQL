CREATE PROCEDURE [usp_Get_Shortlisted] 
/*
Author		:	Nehal
Created ON.	:	01/19/2015
Description :	Get shortlisted master data 
Parameter	:	exec [usp_Get_Shortlisted] 
					--Will provide you param soon   
*/
 @ShortlistedID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		IF(@ShortlistedID <> 0)			
			BEGIN
				SELECT
					SM.ShortlistedID,
					SM.ShortlistedStatusComment,
					SM.ShortlistedStatus,
					SM.MultipleSelectionID,
					MS.ActionTaken,
					MS.ActionTakenDate,
					MS.UserID,
					MS.SelectionID
				FROM [dbo].ShortlistedMaster SM WITH (NOLOCK) 
					LEFT OUTER JOIN MultipleSelection MS WITH (NOLOCK) ON SM.MultipleSelectionID = MS.MultipleSelectionID
				WHERE SM.ShortlistedID = @ShortlistedID
			END

	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

