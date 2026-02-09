
CREATE PROCEDURE [Usp_SC_GetAll_ChatReportActions]
/*
	Author		:	Sunil Patel
	Created date:	7th March 2023
	Description :	Get All Chat Report Actions 
 	Parameters	:	
	
	Exec [Usp_SC_GetAll_ChatReportActions] 1,20,6,'',1
				
*/
	@PageNo INT=1,
	@PageSize INT=0,			
	@ActionType INT= 0,
	@SearchText VARCHAR(100) = '',
	@Status INT= 1, -- 1(Pending) 2(History)
	@CommunityClientID INT = NULL	
AS       
BEGIN          
	BEGIN TRY
		SET NOCOUNT ON; 
				DECLARE  @firstRecord int					
				SET @firstRecord = (@pageNo - 1) * @pageSize 


				IF @SearchText IS NULL 
				 BEGIN
					SET @SearchText = '';
				 END

				
				SELECT CONVERT(VARCHAR,A.ActionDate,100) as ActionDate,A.ActionType,A.Details,A.ActionID,A.CMID,A.SMID,A.ActionStatus
				,ISNULL(CMP.FirstName,'') + ' '+ ISNULL(CMP.LastName,'') as SenderName,ISNULL(CMP_CMID.FirstName,'') + ' '+ ISNULL(CMP_CMID.LastName,'') as MemberName
				,A.NumberofDay
				,COUNT(0) over() as TotalCount
				FROM
				(

				
				 --'Member Reported' 

				SELECT RMT.CreatedDate as ActionDate,5 as ActionType,RMT.CommunityMemberID AS CMID,
											RMT.ReasonText  AS Details,RMT.ReportMemberTxnID as ActionID,RMT.CreatedBy as SMID,RMT.ChatReportActionsID as ActionStatus,RMT.NumberofDay								
									FROM ReportMemberTxn RMT WITH (NOLOCK)
									LEFT JOIN CommunityClientMemberTxn CCMT WITH (NOLOCK) ON CCMT.CommunityMemberID = RMT.CommunityMemberID
									WHERE
									 RMT.CommunityGroupID is null AND CCMT.CommunityClientID = @CommunityClientID
									 AND @Status = CASE WHEN ISNULL(RMT.MemberActionID,1) = 1 THEN  1 ELSE 2 END
									

				UNION ALL --'Message Reported'

				SELECT RCT.CreatedDate as ActionDate,6 as ActionType,RCT.ReportCommunityMemberID AS CMID,
											RCT.ReasonText  AS Details,RCT.ReportChatTxnID as ActionID,RCT.CreatedBy as SMID,RCT.ReasonActionID as ActionStatus,RMT.NumberofDay							
									FROM  ReportChatTxn RCT WITH (NOLOCK)
									LEFT JOIN ReportMemberTxn RMT WITH (NOLOCK) ON RMT.ReportMemberTxnID = RCT.ReportMemberTxnID
									LEFT JOIN CommunityClientMemberTxn CCMT WITH (NOLOCK) ON CCMT.CommunityMemberID = RCT.ReportCommunityMemberID
									WHERE 
									 CCMT.CommunityClientID = @CommunityClientID AND
									 @Status = CASE WHEN ISNULL(RCT.ChatActionID,1) = 1 THEN  1 ELSE 2 END
				)
				A
				INNER JOIN CommunityMemberProfile CMP WITH (NOLOCK) ON CMP.CommunityMemberID = A.SMID
				INNER JOIN CommunityMemberProfile CMP_CMID  WITH(NOLOCK) ON  CMP_CMID.CommunityMemberID = A.CMID				
				WHERE A.ActionType =  CASE WHEN @ActionType <>0 THEN  @ActionType ELSE A.ActionType END
				AND (ISNULL(CMP.FirstName,'') + ' '+ ISNULL(CMP.LastName,'') LIKE '%'+@SearchText+'%'  
				OR A.Details LIKE '%'+@SearchText+'%')
				GROUP BY A.ActionDate,A.ActionType,A.Details,A.ActionID,A.CMID,A.SMID
				,ISNULL(CMP.FirstName,'') + ' '+ ISNULL(CMP.LastName,''),A.ActionStatus,ISNULL(CMP_CMID.FirstName,'') + ' '+ ISNULL(CMP_CMID.LastName,'')
				,A.NumberofDay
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

