

CREATE PROCEDURE [Beta_usp_GetAll_ClientDoableAndDonts]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Get All Record of dbo.ClientDoableAndDonts
	--Parameters	: Exec [Usp_GetAll_ClientDoableAndDonts] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@ClientID int = 0
	--,@IsDoable BIT = 1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ClientDoableAndDonts cc WITH (NOLOCK)
			inner join UserMaster  ccc WITH (NOLOCK) on ccc.UserID=cc.CreatedBy
			WHERE cc.CompanyID=@CompanyID AND ClientID=@ClientID --and IsDoable=@IsDoable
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
		WHERE cc.CompanyID=@CompanyID AND ClientID=@ClientID --and IsDoable=@IsDoable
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

