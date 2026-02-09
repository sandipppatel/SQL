

CREATE PROCEDURE [Beta_usp_GetAll_FromEmailMaster_Byuser]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 15-04-2019
	-- Description	: Get All Record of dbo.FromEmailMaster
	--Parameters	: Exec [Beta_usp_GetAll_FromEmailMaster_Byuser] 
	-- =============================================
	@UserID INT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		SELECT FM.FromEmailID
			  ,FM.Email
			  ,FM.UserName
			  ,FM.Password
			  ,uct.IsActive
			  ,uct.UserID
			  ,UCT.ClientAccountTypeID
			  ,CAT.ClientAccountName
			  ,FM.CompanyServerID
			  ,CSM.ServerName
			  ,CM.CompanyName
			  ,uct.CompanyID
			  ,COUNT(0) OVER () AS TotalCount
		FROM FromEmailMaster FM WITH (NOLOCK)
		LEFT JOIN UserCompanyTxn UCT WITH (NOLOCK) ON uct.FromEmailID=FM.FromEmailID
		LEFT JOIN ClientAccountType CAT WITH (NOLOCK) ON CAT.ClientAccountTypeID=uct.ClientAccountTypeID
		INNER JOIN CompanyServerMaster CSM WITH (NOLOCK) ON CSM.CompanyServerID=FM.CompanyServerID
		INNER JOIN CompanyMaster CM WITH (NOLOCK) ON CM.CompanyID=FM.CompanyID
		WHERE UCT.UserID=@UserID
		ORDER BY FM.CompanyID ASC				
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

