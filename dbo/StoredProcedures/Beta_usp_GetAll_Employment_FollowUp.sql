
CREATE PROCEDURE [Beta_usp_GetAll_Employment_FollowUp]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 08-05-2019
-- Description	: Get All Record of dbo.EmploymentFollowUp
--Parameters	: Exec [Beta_usp_GetAll_Employment_FollowUp] 
-- =============================================
@EmploymentOATXNID int = NULL
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT EmploymentFollowUpID
			,EmploymentOATXNID
			,FollowUpComment
			,FollowUpCommentBy
			,FollowUpCommentedDate=CONVERT(VARCHAR(12),FollowUpCommentedDate,101)
			,UM.DisplayUserName			
		FROM EmploymentFollowUp FU WITH (NOLOCK)
			INNER JOIN UserMaster UM WITH (NOLOCK)
				ON UM.UserID=FU.FollowUpCommentBy
		WHERE EmploymentOATXNID=@EmploymentOATXNID AND FU.CompanyID=@CompanyID
		ORDER BY FollowUpCommentedDate DESC 
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

