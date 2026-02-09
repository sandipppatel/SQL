
CREATE PROCEDURE [Usp_SC_GetAll_CommunityActions]
/*
	Author		:	Sunil Patel
	Created date:	30th Dec 2022
	Description :	Get All Community Pending Actions 
 	Parameters	:	
	DECLARE @tblRoles TT_SC_CommunityGroupRolesType
		INSERT INTO @tblRoles SELECT 1		
	Exec [Usp_SC_GetAll_CommunityActions] 1,20,1242,9560,0,'',1,tblRoles --5946 --9300
					Exec [Usp_SC_GetAll_CommunityActions] 1,20,1311,13187,0,'',1 
*/
	@PageNo INT=1,
	@PageSize INT=0,	
	@CommunityGroupID INT = 0,	
	@CommunityMemberID  INT = 0,
	@ActionType INT= 0,
	@SearchText VARCHAR(100) = '',
	@Status INT= 1, -- 1(Pending) 2(History),
	@dtRoles TT_SC_CommunityGroupRolesType  READONLY
AS       
BEGIN          
	BEGIN TRY
		SET NOCOUNT ON; 
				DECLARE  @firstRecord int	
				--DECLARE @ROLELIST TABLE (ROLEID INT)
				--DECLARE  @RoleID INT = 6
				SET @firstRecord = (@pageNo - 1) * @pageSize 


				IF @SearchText IS NULL 
				 BEGIN
					SET @SearchText = '';
				 END

				--INSERT INTO  @ROLELIST(ROLEID)
				--select distinct CommunityRoleID from CommunityGroupMemberRoleTxn where CommunityGroupID=@CommunityGroupID and CommunityMemberID=@CommunityMemberID

				--SELECT * FROM @ROLELIST 

				
				SELECT CONVERT(VARCHAR,A.ActionDate,100) as ActionDate
					,A.ActionType
					,A.Details
					,A.ActionID
					,A.CMID
					,A.SMID
					,A.ActionStatus
					,A.RoleName
					,A.RoleID
					,ISNULL(CMP.FirstName,'') + ' '+ ISNULL(CMP.LastName,'') as SenderName
					,ISNULL(CMP_CMID.FirstName,'') + ' '+ ISNULL(CMP_CMID.LastName,'') as MemberName
					,A.EventStartTime
					,A.UserTimezone
					,A.NumberofDay
					,A.CommunityRequestTypeID
					,COUNT(0) over() as TotalCount
				FROM
				(
				
				--'Event Request'
				SELECT 	CEM.CreatedDate as ActionDate
					,1 as ActionType
					,CEM.CreatedBy AS CMID
					,'' AS RoleName
					,'' as RoleID
					,CEM.EventStartTime
					,ISNULL(TZ.Identifier,'Eastern Standard Time') AS UserTimezone
					,CEM.EventTitle AS Details
					,CEM.CommunityEventID	as ActionID
					,CEM.CreatedBy as SMID
					,CASE WHEN CEM.IsApproved IS NULL THEN 1 WHEN CEM.IsApproved = 1 THEN 2 ELSE 3 END as ActionStatus
					,0 AS NumberofDay	
					,0 as CommunityRequestTypeID							
				FROM CommunityEventMaster CEM WITH(NOLOCK)						
					LEFT JOIN Timezone TZ  WITH(NOLOCK) 
						ON TZ.ID = CEM.TimezoneID 		
				WHERE CEM.CommunityGroupID = @CommunityGroupID 
					AND @Status = CASE WHEN CEM.IsApproved IS NULL THEN  1 ELSE 2 END
					AND EXISTS (SELECT 1 FROM @dtRoles WHERE ROLEID IN (1,2,14))
						--CASE WHEN @Status = 0
						--ISNULL(CEM.IsApproved,2) =  CASE WHEN @Status = 0 THEN IS NULL ELSE CEM.IsApproved END

				UNION ALL				
				
				--'Mentorship Request'
				SELECT  CR.RequestedDate as ActionDate
					,3 as ActionType
					,CRD.MentorID AS CMID
					,'' AS RoleName
					,'' as RoleID
					,'' AS EventStartTime
					,'' AS UserTimezone
					,CR.Description AS Details
					,CR.CommunityRequestID as ActionID
					,CR.RequestedBy as SMID
					,CASE WHEN CR.IsApprove IS NULL THEN 1 WHEN CR.IsApprove = 1 THEN 2 ELSE 3 END as ActionStatus
					,0 AS NumberofDay				
					,CR.CommunityRequestTypeID							
				FROM CommunityRequest CR WITH (NOLOCK)					
					INNER JOIN CommunityRequestDetail CRD  WITH(NOLOCK)
						 ON   CRD.CommunityRequestID = CR.CommunityRequestID 		
				WHERE CR.CommunityGroupID = @CommunityGroupID 
					--AND CommunityRequestTypeID = 2
					AND CRD.MentorID = @CommunityMemberID
					--AND CR.IsApprove =  CASE WHEN @Status = 0 THEN NULL ELSE 1 END
					AND @Status = CASE WHEN CR.IsApprove IS NULL THEN  1 ELSE 2 END
					AND EXISTS (SELECT 1 FROM @dtRoles WHERE ROLEID IN (4,5))

				UNION ALL --'Role Request'

				SELECT CMR.CreatedDate as ActionDate
					,2 as ActionType
					,CMR.CommunityMemberID AS CMID
					,CRM.CommunityRoleText as RoleName
					,CRM.CommunityRoleID as RoleID
					,'' AS EventStartTime
					,'' AS UserTimezone
					,CMR.Description AS Details
					,CMR.CommunityGroupMemberRoleTxnID as ActionID
					,CMR.CreatedBy as SMID
					,CASE WHEN CMR.IsApproved IS NULL THEN 1 WHEN CMR.IsApproved = 1 THEN 2 ELSE 3 END as ActionStatus
					,0 AS NumberofDay
					,0 as CommunityRequestTypeID								
				FROM CommunityGroupMemberRoleTxn CMR WITH (NOLOCK)	
					INNER JOIN [dbo].[CommunityRoleMaster] CRM WITH(NOLOCK) 
						ON CRM.CommunityRoleID = CMR.CommunityRoleID									
				WHERE CMR.CommunityGroupID = @CommunityGroupID 				
					--AND CMR.IsApproved IS NULL
					AND @Status = CASE WHEN CMR.IsApproved IS NULL THEN  1 ELSE 2 END
					AND EXISTS (SELECT 1 FROM @dtRoles WHERE ROLEID IN (1,14))

				UNION ALL --'Role Assignment'

				SELECT CMR.CreatedDate as ActionDate
					,4 as ActionType
					,CMR.CommunityMemberID AS CMID
					,CRM.CommunityRoleText as RoleName
					,CRM.CommunityRoleID as RoleID
					,'' AS EventStartTime
					,'' AS UserTimezone
					,CMR.Description  AS Details
					,CMR.CommunityGroupMemberRoleTxnID as ActionID
					,CMR.CreatedBy as SMID
					,ISNULL(CMR.MemberActionID,1) as ActionStatus
					,0 AS NumberofDay	
					,0 as CommunityRequestTypeID								
				FROM CommunityGroupMemberRoleTxn CMR WITH (NOLOCK)
					INNER JOIN [dbo].[CommunityRoleMaster] CRM WITH(NOLOCK) 
						ON CRM.CommunityRoleID = CMR.CommunityRoleID									 		
				WHERE CMR.CommunityGroupID = @CommunityGroupID	AND CMR.CommunityMemberID = @CommunityMemberID				
					AND CMR.IsApproved=1
					--WHERE MemberActionID=1 and CommunityMemberID=1 and IsApproved=1
					--AND CMR.MemberActionID=1 																		
					AND @Status = CASE WHEN ISNULL(CMR.MemberActionID,1) = 1 THEN  1 ELSE 2 END

				UNION ALL --'Member Reported' 

				SELECT RMT.CreatedDate as ActionDate
					,5 as ActionType
					,RMT.CommunityMemberID AS CMID
					,'' AS RoleName
					,null as RoleID
					,'' AS EventStartTime
					,'' AS UserTimezone
					,RMT.ReasonText  AS Details
					,RMT.ReportMemberTxnID as ActionID
					,RMT.CreatedBy as SMID
					,RMT.ReportActionsID as ActionStatus
					,RMT.NumberofDay
					,0 as CommunityRequestTypeID									
				FROM ReportMemberTxn RMT WITH (NOLOCK)
				--INNER JOIN CommunityGroupMemberRoleTxn  CMRT WITH (NOLOCK) ON CMRT.CommunityMemberID = RMT.CreatedBy 		
				WHERE RMT.CommunityGroupID = @CommunityGroupID					
					--AND ISNULL(RMT.MemberActionID,0)=@Status
					AND @Status = CASE WHEN ISNULL(RMT.MemberActionID,1) = 1 THEN  1 ELSE 2 END
					--AND CR.IsApprove =  CASE WHEN @Status = 1 THEN NULL ELSE 1 END
					AND EXISTS (SELECT 1 FROM @dtRoles WHERE ROLEID IN (1,14))

				UNION ALL --'Message Reported'

				SELECT RPT.CreatedDate as ActionDate
					,6 as ActionType
					,PT.PostedMemberID AS CMID
					,'' AS RoleName
					,null as RoleID
					,'' AS EventStartTime
					,'' AS UserTimezone
					,RPT.ReasonText  AS Details
					,RPT.ReportPostTxnID as ActionID
					,RPT.CreatedBy as SMID
					,RMT.ReportActionsID as ActionStatus
					,RMT.NumberofDay
					,0 as CommunityRequestTypeID								
				FROM ReportPostTxn RPT WITH (NOLOCK)
					INNER JOIN Post PT  WITH(NOLOCK) 
						ON   PT.POSTID = RPT.POSTID
					LEFT JOIN ReportMemberTxn RMT WITH (NOLOCK) 
						ON RMT.ReportMemberTxnID = RPT.ReportMemberTxnID
					--INNER JOIN CommunityGroupMemberRoleTxn  CMRT WITH (NOLOCK) ON CMRT.CommunityMemberID = RPT.CreatedBy 		
				WHERE PT.CommunityGroupID = @CommunityGroupID					
					--AND ISNULL(RPT.PostActionID,0)=@Status 
					AND @Status = CASE WHEN ISNULL(RPT.PostActionID,1) = 1 THEN  1 ELSE 2 END
					AND EXISTS (SELECT 1 FROM @dtRoles WHERE ROLEID IN (1,14))

				
				UNION ALL --'Event Invitation'

				SELECT CEP.ResponseDate as ActionDate
					,7 as ActionType
					,CEM.CreatedBy AS CMID
					,'' AS RoleName
					,null as RoleID
					,CEM.EventStartTime
					,ISNULL(TZ.Identifier,'Eastern Standard Time') AS UserTimezone
					,CEM.EventTitle AS Details
					,CEP.CommunityEventParticipantID as ActionID
					,CEM.CreatedBy as SMID
					,CEP.EventStatusID as ActionStatus
					,0 AS NumberofDay
					,0 as CommunityRequestTypeID						
				FROM CommunityEventParticipant CEP  WITH (NOLOCK)
					INNER JOIN CommunityEventMaster CEM WITH(NOLOCK)	
						ON CEP.CommunityEventID	= CEM.CommunityEventID
					--INNER JOIN CommunityGroupMemberRoleTxn  CMRT WITH (NOLOCK) ON CMRT.CommunityMemberID = CEM.CreatedBy
					LEFT JOIN Timezone TZ  WITH(NOLOCK) 
						ON TZ.ID = CEM.TimezoneID 		
				WHERE CEM.CommunityGroupID = @CommunityGroupID AND CEP.CommunityMemberID = @CommunityMemberID	
					AND CEM.IsApproved = 1
					--AND ISNULL(CEM.IsApproved,0)=@Status
					--AND CEP.EventStatusID = CASE WHEN @Status = 0 THEN  1 ELSE CEP.EventStatusID END
					AND @Status = CASE WHEN ISNULL(CEP.EventStatusID,1) = 1 THEN  1 ELSE 2 END

				)
				A
				--INNER JOIN CommunityMemberGroup CMG WITH (NOLOCK) ON CMG.CommunityMemberID = A.SMID
				--INNER JOIN CommunityMemberMaster CMM WITH (NOLOCK) ON CMM.CommunityMemberID = A.SMID			 
				INNER JOIN CommunityMemberProfile CMP WITH (NOLOCK) 
					ON CMP.CommunityMemberID = A.SMID
				--INNER JOIN CommunityMemberActivation CMA WITH (NOLOCK) ON CMA.CommunityMemberID = CMM.CommunityMemberID
				INNER JOIN CommunityMemberProfile CMP_CMID  WITH(NOLOCK) 
					ON  CMP_CMID.CommunityMemberID = A.CMID				
				--WHERE  ISNULL(CMA.IsActive,0) = 1 AND A.ActionType =  CASE WHEN @ActionType <>'All Action Types' THEN  ''+ @ActionType+'' ELSE A.ActionType END 
				--WHERE ISNULL(CMG.IsActive,0) = 1 AND
				WHERE A.ActionType =  CASE WHEN @ActionType <>0 THEN  @ActionType ELSE A.ActionType END
					AND (ISNULL(CMP.FirstName,'') + ' '+ ISNULL(CMP.LastName,'') LIKE '%'+@SearchText+'%'  
					OR A.Details LIKE '%'+@SearchText+'%')
				GROUP BY A.ActionDate
					,A.ActionType
					,A.Details
					,A.ActionID
					,A.CMID
					,A.SMID
					,ISNULL(CMP.FirstName,'') + ' '+ ISNULL(CMP.LastName,'')
					,A.ActionStatus
					,ISNULL(CMP_CMID.FirstName,'') + ' '+ ISNULL(CMP_CMID.LastName,'')
					,A.RoleName
					,A.RoleID
					,A.EventStartTime
					,A.UserTimezone
					,A.NumberofDay
					,A.CommunityRequestTypeID	
				Order by A.ActionID  DESC
				
				Offset @firstRecord rows
				FETCH NEXT @pageSize rows ONLY;
						
				
		 SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC USP_SC_ErrorHandling 
	END CATCH;
END

GO

