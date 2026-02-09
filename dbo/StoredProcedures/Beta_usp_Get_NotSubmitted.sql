CREATE PROCEDURE [Beta_usp_Get_NotSubmitted] 
/*
Author		:	Haresh Kyda
Created ON.	:	11/22/2018
Description :	Get Not Submitted master data 
Parameter	:	exec [Beta_usp_Get_NotSubmitted] 
					--Will provide you param soon   
*/
@CompanyID TINYINT=0
,@NotSubmittedID INT = 0
,@SelectionID INT=0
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
					NSM.ReasonID,
					MS.ActionTaken,
					MS.ActionTakenDate,
					MS.UserID,
					MS.SelectionID
					,S.CandidateID
					,S.RequirementID
				FROM [dbo].NotSubmittedMaster NSM WITH (NOLOCK) 
					INNER JOIN MultipleSelection MS WITH (NOLOCK) ON NSM.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				WHERE NSM.NotSubmittedID = @NotSubmittedID
					AND NSM.CompanyID=@CompanyID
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

