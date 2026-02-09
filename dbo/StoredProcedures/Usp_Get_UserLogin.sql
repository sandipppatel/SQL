CREATE PROCEDURE [Usp_Get_UserLogin]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 27-01-2016
	-- Description	: UserLogin for individual UserID
	--Parameters	: Exec [Usp_Get_UserLogin] @UserID=66
	-- =============================================
	@UserID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		select um.UserID
			   ,um.CompanyID	
			   ,um.UserEmail
			   ,um.Password
			   ,LM.LocationName as  OfficeLocation
			   --,um.RoleID
			   ,CASE WHEN um.RoleID = 23 THEN 8
					ELSE um.RoleID END
					AS RoleID
			   ,um.IsActive
			   ,um.IsRemote
			   ,um.IsCallScriptEnabled
			   ,um.DisplayUserName
			   ,RM.RoleName
			   ,um.Extension
			   ,um.CellPhone
			   ,isnull((select uct.UserCompanyTxnID
							   ,uct.UserID
							   ,uct.ClientAccountTypeID
							   ,uct.FromEmailID
							   ,uct.IsActive
							   ,uct.IsDefaultLogin 
							   ,isnull((select top 1 c.FromEmailID
													 ,c.Email
													 ,c.UserName
													 ,c.Password
													 ,c.CompanyServerID
													 ,c.IsActive
													 ,c.UserID
													 ,c.ClientAccountTypeID
													 ,isnull((select top 1 csm.CompanyServerID
																			  ,csm.ServerName
																			  ,csm.Port
																			  ,csm.IsSMTPOrPOP3
																			  ,csm.IsSSLRequired
																			  ,csm.IsActive
																			  ,csm.CompanyID					 
																	from CompanyServerMaster csm with (nolock)
																		where csm.CompanyServerID = c.CompanyServerID	
														for xml PATH('CompanyServerMaster'), type				
													) ,'')				 
										from FromEmailMaster c with (nolock)
											where c.FromEmailID = uct.FromEmailID 
									for xml PATH('FromEmailMaster'), type				
									) ,'')
								,isnull((select cat.ClientAccountTypeID
												,cat.Perfix
												,cat.ClientAccountName 
									from ClientAccountType cat with (nolock)
										where cat.ClientAccountTypeID = uct.ClientAccountTypeID
										for xml PATH('ClientAccountType'), type
								),'') 
			from UserCompanyTxn uct with (nolock)
				where uct.UserID = um.UserID
				for xml PATH('UserCompanyTxn'), type
	    ),'') as 'UserCompanyTxns'
		,IsSurveySubmit = (CASE WHEN NOT EXISTS
						  (
							 SELECT 1
							 FROM SurveyReviewPeriod WITH (NOLOCK)
							 WHERE CAST(GETDATE() AS DATE) BETWEEN CAST(StartDate AS DATE) AND CAST(EndDate AS DATE)
						  )
							 THEN 1
						   ELSE 
							    ISNULL((
								SELECT TOP 1 1
								    FROM UserRepliedWith URW WITH (NOLOCK)
								    INNER JOIN UserMaster ums WITH (nolock) ON ums.UserID = URW.UserID
								    WHERE ums.UserID = @UserID
								    AND ReviewPeriodID IN
								    (
									   SELECT ReviewPeriodID
									   FROM SurveyReviewPeriod WITH (NOLOCK)
									   WHERE CAST(GETDATE() AS DATE) BETWEEN CAST(StartDate AS DATE) AND CAST(EndDate AS DATE)
								    )
								), 0)
							 END
							 )	
		,IsRangamCaresUser = (CASE WHEN um.RoleID = 23 THEN 1
									ELSE 0 END)
	from UserMaster um with (nolock)
	inner join RoleMaster RM with (nolock) on rm.RoleID=um.RoleID
	INNER JOIN LocationMaster LM with (nolock) on LM.LocationId = UM.LocationId
	LEFT JOIN 
			(
			select userID,
			convert(bit,min(case when ApiPortalID = 1 then convert(int,IsAccess) end)) Monster,
			convert(bit,min(case when ApiPortalID = 2 then convert(int,IsAccess) end)) CareerBuilder
			from UserApiAccess where userID=@UserID
			group by UserID
			) UserAPI on UserAPI.UserID=um.UserID
	where um.UserID=@UserID
	for xml path('UserLogin')
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

