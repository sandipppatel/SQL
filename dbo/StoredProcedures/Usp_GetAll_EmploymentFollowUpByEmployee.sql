CREATE PROCEDURE [Usp_GetAll_EmploymentFollowUpByEmployee]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: Get All Record of dbo.EmploymentFollowUp
	--Parameters	: Exec [Usp_GetAll_EmploymentFollowUpByEmployee] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@EmploymentOATXNID int = NULL	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM EmploymentFollowUp WITH (NOLOCK) 
				WHERE EmploymentOATXNID=@EmploymentOATXNID
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT EmploymentFollowUpID
			,EmploymentOATXNID
			,FollowUpComment
			,FollowUpCommentBy
			,FollowUpCommentedDate=CONVERT(VARCHAR(20),FollowUpCommentedDate,101)
			,UM.DisplayUserName
			,COUNT(0) OVER () AS TotalCount
		FROM EmploymentFollowUp FU WITH (NOLOCK)
			INNER JOIN UserMaster UM WITH (NOLOCK)
				ON UM.UserID=FU.FollowUpCommentBy
		WHERE EmploymentOATXNID=@EmploymentOATXNID
		ORDER BY FollowUpCommentedDate
		DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

