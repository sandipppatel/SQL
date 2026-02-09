

CREATE PROCEDURE [dbo].[Usp_Report_TRKPISummary_OLD]
-- --=============================================
--	--Author		: SANDIP PATEL 
--	--Create date	: 07-09-2016
--	--Description	: Get Summary of Key Performance Indicator of Recruiters.
--	--Parameters	: Exec Usp_Report_TRKPISummary  1,20, '2016-01-01', '2016-12-31',0
-- --=============================================
--Declare 
@PageNo INT = 0,
@PageSize INT = 20,
@StartDate Datetime = NULL,
@EndDate Datetime = NULL,
@UserID INT = 0 
AS
BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

			 	DECLARE @FirstRec INT
				SELECT @FirstRec = (@PageNo - 1) * @PageSize
			--select @StartDate = '2016-10-19 00:00:00.000'
			--select @EndDate = '2016-10-19 23:59:01.000'

			;WITH q
			AS (
				SELECT UserID,
					ParentUserID	
				FROM UserReportAuthority WITH(NOLOCK)  
				WHERE ParentUserID = @UserID  
				
				UNION ALL
				
				SELECT m.UserID,
					m.ParentUserID
				FROM UserReportAuthority m WITH(NOLOCK)  
				JOIN q ON m.ParentUserID = q.UserID
				)
				Select  ST.RequirementID, 
						st.RequirementCode,	
						st.UserID ,
						st.SubmittedBy 
						,cast(ST.CreatedDate AS date) RequirementCreatedDate
						,SubmittedCount = Count(st.UserID)
						,isnull(STR(RTT.RequirementTotalTime),'')	as TimeBtwReqAssigntoCallConv			 
						-----------------------------------START Changes made by Nehal T - 06/23/2017 ------------------------------------------------------
						,SubmissionAvgInDays = Convert(varchar(5),(AVG( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) / 1440))
							--+' Day(s) '
							--,SubmissionAvgInDaysGroup = Convert(varchar(5),(AVG( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) / 1440))/COUNT(st.SubmittedBy)
						,
						SubmissionAvgInTime = 
							Convert(varchar(8) ,((AVG( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) % 1440)/ 60),108)
							+':'+
							Convert(varchar(8) ,(AVG( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) % 60),108)
							+':'+
							Convert(varchar(8) ,(AVG( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) % 60)/10,108)
					 
						,FirstSubmissionInDays =  Convert(varchar(5),(MIN( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) / 1440))
							--+' Day(s) '
						,FirstSubmissionInTime = 
							Convert(varchar(6) ,((MIN( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) % 1440)/ 60))
							+':'+
							Convert(varchar(6) ,(MIN( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) % 60))
							+':'+
							Convert(varchar(6) ,(MIN( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) % 60)/10)
						---------------------------------------END Changes made by Nehal T - 06/23/2017 ------------------------------------------------------
						,isnull(STR(NCR.NoofCallMade),'') AS NoofCallMade
						,isnull(STR(qc.NoofRejected),'') AS NoofRejected
						,isnull(STR(IR.TotalRef),'') AS InterviewReference 
						,COUNT(0) OVER() AS TotalCount						 
				from  vw_SubmissionByUser st WITH(NOLOCK)
				Left Outer JOIN 
					(
						Select Sum(isnull([No. of Calls Made],0)) NoofCallMade, UserID, RequirementID from vw_NoofCallByRecruiter  WITH(NOLOCK) 
							Where [Call Date] between @StartDate and @EndDate
							Group by UserID, RequirementID
					)NCR ON NCR.UserID = st.UserID and NCR.RequirementID = st.RequirementID
				Left Outer Join 
				(
						Select UserID, RequirementID, Sum(isnull(RequirementTAT,0)) RequirementTotalTime 
						from vw_RequirementTAT RT  WITH(NOLOCK) Where  RT.CreatedDate between @StartDate and  @EndDate 
						Group by RequirementID, UserID

				)RTT on RTT.UserID = st.UserID and RTT.RequirementID = st.RequirementID
				Left Outer Join 
				(
						Select UserID, RequirementID, Sum(isnull([rejected count],0)) NoofRejected
						from vw_QualityCheck q  WITH(NOLOCK) Where  q.CreatedDate between @StartDate and  @EndDate 
						Group by RequirementID, UserID
				)QC ON QC.UserID = NCR.UserID and QC.RequirementID = NCR.RequirementID

				LEFT OUTER JOIN 
				(
						Select UserID, RequirementID, Sum(isnull(CAST(totalRef as int),0)) TotalRef 
						from vw_InterviewReference  IR  WITH(NOLOCK) Where  IR.CreationDate between @StartDate and  @EndDate 
						Group by RequirementID, UserID
				)IR ON IR.UserID = NCR.UserID and IR.RequirementID = NCR.RequirementID


				Where CAST( st.ActionTakenDate AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, st.ActionTakenDate) AS DATE)
										AND CAST(ISNULL(@EndDate, st.ActionTakenDate) AS DATE)
					AND st.UserID <> 94
					AND ( (Exists(Select 1 From UserMaster  WITH(NOLOCK)  Where UserID = @UserID and RoleID in (1,6)) and 1=1)
							OR
								(Exists(Select 1 From UserMaster  WITH(NOLOCK)  Where UserID = @UserID and RoleID in (8,14,2)) and (ST.UserID in (SELECT m.UserID
										FROM ( 
											SELECT q.UserID FROM q			
													UNION			
											SELECT @UserID
											) m
										INNER JOIN UserMaster um  WITH(NOLOCK)  ON um.UserID = m.UserID
										WHERE um.IsActive = 1
									))
									)
						)

				group by st.UserID ,
							st.SubmittedBy, 
							st.RequirementCode, 
							ST.RequirementID , 
							cast(ST.CreatedDate AS date)
							,NCR.NoofCallMade 
							,RTT.RequirementTotalTime
							,qc.NoofRejected
							,IR.TotalRef

				ORDER BY st.UserID 
				OFFSET @FirstRec Rows
						FETCH NEXT @PageSize Rows ONLY
						OPTION (RECOMPILE);


	 
			SET NOCOUNT OFF; 
 
		 END TRY
         BEGIN CATCH
				
             EXEC dbo.Usperrorhandling;
         END CATCH;
END;

GO

