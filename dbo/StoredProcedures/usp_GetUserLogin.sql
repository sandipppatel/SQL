CREATE PROCEDURE [usp_GetUserLogin]
-- =============================================
-- Author:		nikita
-- Create date: 23-09-2015
-- Description:get GetUserLogin by Id to genrate UserEmail
-- Parameters	:	Exec [usp_GetUserLogin] 'nikita@rangam.com','aJ5zPXMfmfg='
--Updtae by : Haresh Kyada 
--set isactive =1 if there is same email have multiple user 
-- =============================================
	-- Add the parameters for the stored procedure here	
	@UserEmail nvarchar(255)=null 
    ,@Password  nvarchar(100)=null
	,@UserID int =0
	,@Flag int=0
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	IF(@Flag=0)
	BEGIN
		--declare @UserID int =0
	
		SELECT @UserID=UM.UserID From UserMaster Um with (nolock)
		INNER JOIN UserCompanyTxn UCT with (nolock)
			on uct.UserID = um.UserID
	 where UM.IsActive=1 and uct.IsActive=1 AND
		UCT.IsDefaultLogin=1
		AND um.UserEmail=@UserEmail
		and um.[Password]=@Password
		IF(@userID<>0)
			BEGIN
				if not exists(select 1 from UserAttendance where UserID=@userId 
					and DateDiff(d, intime, GETDATE()) = 0)			 
					BEGIN	
						insert into UserAttendance(UserID,InTime,Outtime)
							values(@UserID,getdate(),null)
					END
				ELSE
					BEGIN
						Update UserAttendance set OutTime=null
							where UserID=@userID and DateDiff(d, intime, GETDATE()) = 0
					END
				if  exists(select 1 from UserBreakTime where UserID=@userId and InTime is null
					and DateDiff(d, OutTime, GETDATE()) = 0)	
				begin
						Update UserBreakTime set InTime=GETDATE()
						where  UserID=@userId 
								and InTime is null 
								and DateDiff(d, OutTime, GETDATE()) = 0
					end
			END

	
	select top 1 um.UserID
			   ,um.CompanyID	
			   ,um.UserEmail
			   ,um.Password
			   ,LM.LocationName as OfficeLocation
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
			   ,UserAPI.Monster
			   ,UserAPI.CareerBuilder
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
								    WHERE ums.UserEmail = @UserEmail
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
		 -- ISNULL((Select TOP 1 1 From UserRepliedWith URW WITH(NOLOCK)
			--	INNER JOIN UserMaster ums with(nolock) on ums.UserID=URW.UserID
			--WHERE ums.UserEmail= @UserEmail  AND ReviewPeriodID = 5),0)
			
	FROM UserMaster um WITH (NOLOCK)
		INNER JOIN RoleMaster RM WITH (NOLOCK) ON rm.RoleID=um.RoleID
		LEFT JOIN LocationMaster LM WITH (NOLOCK) ON lm.LocationId = um.LocationId
		LEFT JOIN 
			(
			select uai.userID,
			convert(bit,min(case when ApiPortalID = 1 then convert(int,IsAccess) end)) Monster,
			convert(bit,min(case when ApiPortalID = 2 then convert(int,IsAccess) end)) CareerBuilder
			from UserApiAccess UAI with(nolock)
				inner join UserMaster um with(nolock) on uai.UserID=um.UserID
			where um.UserEmail=@UserEmail and um.Password=@Password
			group by uai.UserID
			) UserAPI on UserAPI.UserID=um.UserID
		
	where um.UserEmail=@UserEmail
	and um.Password=@Password and um.IsActive=1
	for xml path('UserLogin')
	END
	ELSE IF (@Flag=1)
		BEGIN
			if exists(select 1 from UserAttendance where UserID=@userId and DateDiff(d, intime, GETDATE()) = 0)
				BEGIN
					Update UserAttendance set OutTime=getdate() 
						where UserID=@userId and DateDiff(d, intime, GETDATE()) = 0
				END
		END
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

