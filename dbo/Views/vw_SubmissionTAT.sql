
CREATE VIEW [dbo].[vw_SubmissionTAT]
AS
-------------------------------------------------------------------------------------------------------------
 Select  ST.RequirementID,
	 st.UserID ,st.SubmittedBy, st.RequirementCode	
	 ,cast(ST.CreatedDate AS date) CreatedDate
	 ,SubmittedCount = Count(st.UserID)
	,SubmissionAvgTime = Convert(varchar(5),(AVG( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) / 1440))
		+'Day '+
		Convert(varchar(6) ,((AVG( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) % 1440)/ 60))
		+':'+
		Convert(varchar(6) ,(AVG( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) % 60))
		+':'+
		Convert(varchar(6) ,(AVG( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) % 60)/10)
			
								 
	 ,FirstSubmissionTime =  Convert(varchar(5),(MIN( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) / 1440))
		+'Day '+
		Convert(varchar(6) ,((MIN( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) % 1440)/ 60))
		+':'+
		Convert(varchar(6) ,(MIN( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) % 60))
		+':'+
		Convert(varchar(6) ,(MIN( CAST(DateDiff( MINUTE, cast(ST.CreatedDate AS datetime), cast(st.ActionTakenDate as datetime)) AS BIGINT)) % 60)/10)
								 
						 
from  vw_SubmissionByUser st  
group by st.UserID ,st.SubmittedBy, st.RequirementCode, ST.RequirementID , cast(ST.CreatedDate AS date)

GO

