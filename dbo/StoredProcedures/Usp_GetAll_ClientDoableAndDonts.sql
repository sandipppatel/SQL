

CREATE PROCEDURE [Usp_GetAll_ClientDoableAndDonts]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 22-Jan-16
	-- Description	: Get All Record of dbo.ClientDoableAndDonts
	--Parameters	: Exec [Usp_GetAll_ClientDoableAndDonts] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@ClientID int = 0
	,@IsDoable BIT = 1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ClientMaster WITH (NOLOCK)
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ClientDoableAndDontsID,
				ClientID,
				Note,
				CreatedBy,
				CurrentDate,
				IsDoable,
				ccc.DisplayUserName,
				ccc.RoleID,
				COUNT(0) OVER () AS TotalCount
		FROM ClientDoableAndDonts cc WITH (NOLOCK)
			inner join UserMaster  ccc WITH (NOLOCK) on ccc.UserID=cc.CreatedBy
		WHERE 
			 ClientID=@ClientID and IsDoable=@IsDoable
		ORDER BY CurrentDate desc
	    OFFSET @firstRecord rows
		FETCH NEXT @pageSize rows ONLY

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

