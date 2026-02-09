CREATE PROCEDURE [Usp_Get_UserByAccountType]
	-- =============================================
	-- Author		: Nehal
	-- Create date	: 18-01-2016
	-- Description	: Usp_GetAll_UserByUserIds
	--Parameters	: Exec [Usp_Get_UserByAccountType] 1
						-- Used this stored procedure in Submission Review Details
	-- =============================================
	@ClientAccountTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		--return PersistSvr<UserMaster>.GetAll()
  --              .Include(s => s.UserCompanyTxns)
  --              .Include(s => s.RoleMaster)
  --              .Where(sd => sd.UserCompanyTxns.Where(dd => dd.IsActive == true && dd.ClientAccountTypeID == clientAccountTypeID)
  --                      .Select(aa => aa.UserID).Contains(sd.UserID)).ToList();

		SELECT Um.UserID 
		,UM.DisplayUserName
		FROM UserMaster UM WITH (NOLOCK) 
			LEFT OUTER JOIN UserCompanyTxn UCT WITH (NOLOCK) ON UM.UserID = UCT.UserID
			INNER JOIN RoleMaster RM WITH (NOLOCK) ON UM.RoleID = RM.RoleID
		WHERE UCT.IsActive = 1 
			AND	UCT.ClientAccountTypeID = @ClientAccountTypeID
			AND RM.RoleID IN (2,9,14) --AM,RC,TL
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

