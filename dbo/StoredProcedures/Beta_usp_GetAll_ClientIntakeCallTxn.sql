CREATE PROCEDURE [Beta_usp_GetAll_ClientIntakeCallTxn]
	-- =============================================
	-- Author		: Nehal Thakkar
	-- Create date	: 02-01-2022
	-- Description	: Get All Record of dbo.ClientIntakeCallTxn
	--Parameters	: Exec [Beta_usp_GetAll_ClientIntakeCallTxn] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@ClientID int = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ClientIntakeCallTxn cc WITH (NOLOCK)
				INNER JOIN UserMaster  ccc WITH (NOLOCK) ON ccc.UserID = cc.CreatedBy
			WHERE cc.CompanyID = @CompanyID 
				AND ClientID = @ClientID 
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT 
			[IntakeCallTxnID],
			[ClientID],
			[IntakeCallOrSpotlightCallNotes],
			ccc.CompanyID,
			cc.CreatedBy,
			cc.CreatedDate,
			cc.ModifiedBy,
			cc.ModifiedDate,
			ccc.DisplayUserName,
			ccc.RoleID,
			COUNT(0) OVER () AS TotalCount
		FROM ClientIntakeCallTxn cc WITH (NOLOCK)
			INNER JOIN UserMaster  ccc WITH (NOLOCK) ON ccc.UserID = cc.CreatedBy
			WHERE cc.CompanyID = @CompanyID 
				AND ClientID = @ClientID
		ORDER BY cc.CreatedDate desc
	    OFFSET @firstRecord rows
		FETCH NEXT @pageSize rows ONLY

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

