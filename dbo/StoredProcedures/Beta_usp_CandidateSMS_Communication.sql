

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [dbo].[Beta_usp_CandidateSMS_Communication] 
/*
	Author		:	Sweta Rana
	Created date:	4-12-2018
	Description	:	Candidate SMS					
 	Parameters	:	EXEC  [dbo].[Beta_usp_CandidateSMS_Communication]
      @CompanyID =1  ,
      @IsRangamCares=0,  
      @PageNo  = 1,    
      @PageSize  = 20,        
      @CandidateID  = 2831110  ,
      @SearchString = Null,  
      @RoleID=0  ,
	  @UserID =2230
--============================================== 
--Changes History
--SrNo		Date		Updated by					Desc
--1		2025-08-13		Sunil Jadhav		resmoved roleID <>23 from IsRangamCares search 
*/
--DECLARE
	@CompanyID tinyint=0,
	@IsRangamCares bit=0,	
	@PageNo INT = 1,  
	@PageSize INT = 20,
	@CandidateID int= 0,
	@SearchString varchar(100)=NULL,
	@RoleID int=0,
	@UserID INT = 0
	
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
	DECLARE @Inhouse INT =0
	DECLARE @InHouseClientID INT=110
		
	SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
		inner join UserPermission UM WITH(NOLOCK)
			ON UM.PermissionID=P.PermissionID 
	WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@UserID

	DECLARE @FirstRec INT  
	SELECT @FirstRec = (@PageNo - 1) * @PageSize 

	IF(@RoleID=23)
		BEGIN
		
			SELECT SMS.SMSID
				,sms.SMSBody
				,FORMAT(sms.SMSDateTime , 'MM/dd/yyyy HH:mm:ss') AS SMSDate
				,rm.RequirementID
				,ISNULL(rm.RequirementCode,'--') AS RequirementCode
				,SMSStatus = CASE WHEN IsSMSReceiveOrSend = 1 THEN 'Send' ELSE  'Receive' END
				,SMSSent = CASE WHEN SMSActualStatus = 1 THEN 'Success' WHEN SMSActualStatus = 0 THEN  'Failed' ELSE '--' END
				,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SMSLogby
				,um.UserID as SMSLogByID
		 		,COUNT(1) over() as TotalCount			
			FROM SMSMaster SMS WITH(NOLOCK)
				Left JOIN RequirementMaster rm WITH(NOLOCK)
					ON rm.RequirementID=SMS.RequirementID
				LEFT JOIN UserMaster um WITH(NOLOCK)
					ON um.UserID=SMS.UserID
				AND ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR ISNULL(RM.RequirementID,0)=0
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)
								))))	
			WHERE SMS.CandidateID=@CandidateID AND
			((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND sms.SMSBody LIKE '%' + @SearchString + '%' 
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
				AND		
			 SMS.CompanyID=@CompanyID
			--AND UM.RoleID = 23
			Order by SMS.SMSID desc  
				OFFSET @FirstRec Rows  
			FETCH NEXT @PageSize ROWS ONLY;  
		END
	ELSE
		BEGIN
			IF (@IsRangamCares = 0)
		BEGIN
		
			SELECT SMS.SMSID			
				,sms.SMSBody
				,FORMAT(sms.SMSDateTime , 'MM/dd/yyyy HH:mm:ss') AS SMSDate
				,rm.RequirementID
				,ISNULL(rm.RequirementCode,'--') AS RequirementCode
				,SMSStatus = CASE WHEN IsSMSReceiveOrSend = 1 THEN 'Send' ELSE  'Receive' END
				,SMSSent = CASE WHEN SMSActualStatus = 1 THEN 'Success' WHEN SMSActualStatus = 0 THEN  'Failed' ELSE '--' END
				,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SMSLogby
				,um.UserID as SMSLogByID
		 		,COUNT(1) over() as TotalCount			
			FROM SMSMaster SMS WITH(NOLOCK)
			INNER JOIN RequirementMaster rm WITH(NOLOCK)
					ON rm.RequirementID=SMS.RequirementID
				LEFT JOIN UserMaster um WITH(NOLOCK)
					ON um.UserID=SMS.UserID
				AND ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR ISNULL(RM.RequirementID,0)=0
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)
								))))	
			WHERE SMS.CandidateID=@CandidateID AND
			((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND sms.SMSBody LIKE '%' + @SearchString + '%' 
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
				AND	 SMS.CompanyID=@CompanyID
			--AND UM.RoleID <> 23
			Order by SMS.SMSID desc  
				OFFSET @FirstRec Rows  
			FETCH NEXT @PageSize ROWS ONLY;  
		END
		ELSE
		BEGIN	
		
			SELECT SMS.SMSID
				,sms.SMSBody
				,FORMAT(sms.SMSDateTime , 'MM/dd/yyyy HH:mm:ss') AS SMSDate
				,rm.RequirementID
				,ISNULL(rm.RequirementCode,'--') AS RequirementCode
				,SMSStatus = CASE WHEN IsSMSReceiveOrSend = 1 THEN 'Send' ELSE  'Receive' END
				,SMSSent = CASE WHEN SMSActualStatus = 1 THEN 'Success' WHEN SMSActualStatus = 0 THEN  'Failed' ELSE '--' END
				,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SMSLogby
				,um.UserID as SMSLogByID
		 		,COUNT(1) over() as TotalCount			
			FROM SMSMaster SMS WITH(NOLOCK)
				Left JOIN RequirementMaster rm WITH(NOLOCK)
					ON rm.RequirementID=SMS.RequirementID
				LEFT JOIN UserMaster um WITH(NOLOCK)
					ON um.UserID=SMS.UserID
				AND ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR ISNULL(RM.RequirementID,0)=0
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)
								))))
			WHERE SMS.CandidateID=@CandidateID AND
				((
					(
						@SearchString <> ''
						AND @SearchString IS NOT NULL
						)
					AND sms.SMSBody LIKE '%' + @SearchString + '%' 
					)
				OR (
					(
						@SearchString IS NULL
						OR @SearchString = ''
						)
					AND (1 = 1)
					))
					AND SMS.CompanyID=@CompanyID
				   --AND UM.RoleID <> 23
				Order by SMS.SMSID desc  
					OFFSET @FirstRec Rows  
				FETCH NEXT @PageSize ROWS ONLY;  
		END;
		END

	 END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

