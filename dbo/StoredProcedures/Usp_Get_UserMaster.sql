
CREATE PROCEDURE [Usp_Get_UserMaster]
	-- =============================================
	-- Created By	: Nikita Shah
	-- Create date	: 27-01-2016
	-- Description	: UserMaster for individual UserID
	-- Parameters	: Exec [Usp_Get_UserMaster]  @UserID=1078
	-- Updated By	: Sandip Patel (Get Location based on UserID)
					--Shailesh Desai(Get StartDate & EndDate based on UserID from RemoteUserLogin)
					--Shailesh Desai(14-10-2016 - Get User Cell Phone)
	-- =============================================
	@UserID INT = 0
	,@Email VARCHAR(255)=null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT um.UserID
			  ,um.UserEmail
			  ,um.Password
			  ,um.LocationID ----LM.LocationName
			  ,um.RoleID
			  ,um.IsActive
			  ,um.IsRemote
			  ,um.DisplayUserName
			  ,um.WorkPhone
			  ,um.Extension
			  ,um.CompanyID
			  ,um.IsCallScriptEnabled
			  ,(select top 1 IsEligible from UserIncentive where UserID=um.UserID order by EffectiveDate desc) as IsEligibleForIncentive
			  , (select top 1 UserActiveFromID from UserActiveFrom where UserID=um.UserID order by UserActiveFromDate desc) as UserActiveFromID
			  ,isnull((select top 1 ParentUserID from UserReportAuthority where UserID=um.UserID),null) as ReportTo
			  ,CONVERT(VARCHAR(10),RemoteUserLogin.StartDate,101) as StartDate
			  ,CONVERT(VARCHAR(10),RemoteUserLogin.EndDate,101) as EndDate
			  ,um.CellPhone
			,StateAlerts= STUFF(
                 (SELECT ',' + convert(varchar,StateID) FROM UserAlerts Where UserID=UM.UserID
				  FOR XML PATH ('')), 1, 1, ''
               ) 
		FROM UserMaster um WITH (NOLOCK) LEFT OUTER JOIN
                         RemoteUserLogin WITH (NOLOCK) ON um.UserID = RemoteUserLogin.UserID
		----left outer join UserIncentive ui WITH (NOLOCK) on ui.UserID=um.UserID
		----left outer join UserActiveFrom uaf WITH (NOLOCK) on uaf.UserID=um.UserID
		--LEFT OUTER JOIN LocationMaster LM WITH(NOLOCK) ON LM.LocationId = UM.LocationID
		WHERE um.UserID = @UserID
		or (um.UserEmail=@Email and IsActive=1)

		 --Select UserSignatureID
			--  ,UserSignatureTitle
			--  ,UserSignatureDescription
			--  ,IsDefaultSelection
			--  ,UserID
	  -- from UserSignature where UserID = @UserID


		Select  UCT.UserCompanyTxnID
			   ,UCT.UserID
			   ,UCT.ClientAccountTypeID
			   ,UCT.FromEmailID
			   ,UCT.IsActive
			   ,UCT.IsDefaultLogin
			   ,CAT.ClientAccountName
	   from UserCompanyTxn UCT 
	   INNER JOIN ClientAccountType CAT WITH (NOLOCK) on CAT.ClientAccountTypeID=UCT.ClientAccountTypeID
	  where UserID = @UserID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

