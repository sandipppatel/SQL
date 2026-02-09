CREATE PROCEDURE [Beta_usp_GetUserLoginByID]
-- =============================================
-- Author:		Shailesh Desai
-- Create date: 06-April-2023
-- Description:get GetUserLogin by Id to genrate UserEmail
-- Parameters	: Exec [Beta_usp_GetUserLoginByID]1341

-- =============================================
	-- Add the parameters for the stored procedure here	
	@UserID int =0	
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	

	SET NOCOUNT ON;
	
			DECLARE @CompanyID TINYINT =0
			
			IF(@userID<>0)
				BEGIN	
								 
					IF NOT EXISTS(SELECT 1 FROM UserAttendance WITH(NOLOCK) WHERE UserID=@userId AND DATEDIFF(d, intime, GETDATE()) = 0)			 
						BEGIN	
							INSERT INTO UserAttendance(UserID,InTime,Outtime,CompanyID)
								VALUES(@UserID,GETDATE(),NULL,@CompanyID)
						END
					ELSE
						BEGIN
							Update UserAttendance set OutTime=null
								where UserID=@userID and DateDiff(d, intime, GETDATE()) = 0
						END
					
					IF  EXISTS(SELECT 1 FROM UserBreakTime WITH(NOLOCK) WHERE UserID=@userId AND InTime IS NULL AND DATEDIFF(d, OutTime, GETDATE()) = 0)	
						BEGIN
							UPDATE UserBreakTime SET InTime=GETDATE()
							WHERE  UserID=@userId 
								AND InTime IS NULL 
								AND DATEDIFF(d, OutTime, GETDATE()) = 0
						END
			
					SELECT um.UserID
						,um.CompanyID			   	
						,CM.CompanyName
						,um.UserEmail
						,um.Password
						,LM.LocationName as OfficeLocation
						,um.RoleID
						,um.IsActive
						,um.IsRemote
						,um.IsCallScriptEnabled
						,um.DisplayUserName
						,RM.RoleName
						,um.Extension
						,um.CellPhone
						,AccessAllAccount=case when um.RoleID in(8,10,14) then 0 else 1 end
						,IsSurveySubmit =ISNULL((SELECT top 1 ISNULL(URW.ReviewPeriodID,-1)
							FROM SurveyReviewPeriod SD WITH (NOLOCK)
							LEFT JOIN UserRepliedWith URW WITH (NOLOCK)
								ON URW.ReviewPeriodID=SD.ReviewPeriodID
								AND URW.UserID=UM.UserID
							WHERE CAST(CAST(GETDATE() AS DATE) AS DATETIME)>=StartDate
							AND CAST(CAST(GETDATE() AS DATE) AS DATETIME)<=EndDate
							
							--ORDER BY SD.ReviewPeriodID DESC
						),1)
                        ,UCL.AttemptCount
						,ucl.IsLocked 
						,UserTokenID=isnull(token.UserTokenID,0)
						,um.WorkPhone
						,ISNULL(FEM.FromEmailID,0) AS FromEmailID --Added by Drashti on 7th Jun 2020
						,ISNULL(CUT.ClientID,0) AS ClientID
						,um.IsTwoStepEnable
						,IsTwoStepEnableForUser=ISNULL(CMs.IsTwoStepEnableForUser,0)						
						,um.PasswordHashEncoded
						,um.Salt
					FROM UserMaster um WITH (NOLOCK)
						INNER JOIN RoleMaster RM WITH (NOLOCK) ON rm.RoleID=um.RoleID
						LEFT JOIN LocationMaster LM WITH (NOLOCK) ON lm.LocationId = um.LocationId
						LEFT JOIN CompanyMaster CM WITH (NOLOCK) ON CM.CompanyID=um.CompanyID
						LEFT JOIN UserTokenTxn UTT WITH (NOLOCK) ON UTT.UserId=um.UserID
						LEFT JOIN UserLockInformation UCL WITH (NOLOCK) ON UCL.UserID=um.UserID
						LEFT JOIN UserTokenTxn token WITH(NOLOCK) ON token.UserId = Um.UserID AND token.IsActive=1
						LEFT JOIN FromEmailMaster FEM WITH (NOLOCK) ON FEM.UserID = um.UserID --Added by Drashti on 7th Jun 2020
						LEFT JOIN ClientUserTxn CUT WITH(NOLOCK) ON CUT.UserID = um.UserID
						LEFT JOIN ClientMaster CMs WITH(NOLOCK) ON CMs.ClientID = CUT.ClientID
					WHERE um.UserID=@userID

					SELECT uct.UserCompanyTxnID
						,uct.UserID
						,uct.IsDefaultLogin
						,uct.IsActive
						,uct.ClientAccountTypeID
						,uct.CompanyID
						,CM.CompanyName
						,CM.CompanyCode		
						,c.FromEmailID
						,FromEmail=c.Email
						,SMTPUserName=c.UserName
						,SMTPPassword=c.Password		
						,csm.CompanyServerID
						,SMTPServerName=csm.ServerName
						,SMTPPort=csm.Port
						,csm.IsSSLRequired
						,cat.ClientAccountTypeID
						,cat.ClientAccountName						
					FROM UserCompanyTxn uct WITH (NOLOCK)
						INNER JOIN ClientAccountType cat WITH (NOLOCK) ON cat.ClientAccountTypeID=uct.ClientAccountTypeID
						INNER JOIN FromEmailMaster c WITH (NOLOCK) ON c.fromemailId=uct.fromEmailID
						INNER JOIN CompanyServerMAster CSM WITH (NOLOCK) ON CSM.CompanyServerID=c.CompanyServerID
						LEFT JOIN CompanyMaster CM WITH (NOLOCK) ON CM.CompanyID=uct.CompanyID		
						INNER JOIN usermaster um WITH (NOLOCK) ON um.userId=uct.userID
					WHERE um.UserID=@userID
						--AND um.Password=@Password
					   
				    EXECUTE Beta_usp_IU_UserLockInformation  @userID
				END
			
		
	
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

