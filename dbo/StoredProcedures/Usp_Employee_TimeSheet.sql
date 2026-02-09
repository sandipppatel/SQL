CREATE PROCEDURE [dbo].[Usp_Employee_TimeSheet]
/*
	Author		:	Haresh
	Created date:	09-Oct-2014
	Description :	Get Employee timesheet details...
 	Parameters	:	Exec [Usp_Employee_TimeSheet] 1 , 20, 508732
*/
	@PageNo INT=1,
	@PageSize INT=20,
	@CandidateID int =null
AS       
BEGIN          
	BEGIN TRY
	SET NOCOUNT ON; 
		declare  @firstRecord int	
	SET @firstRecord = (@pageNo - 1) * @pageSize  
	select 
		row_number() over(order by  EM.CandidateID asc) SrNo
		,convert(varchar(12),QB_Txn_Date,101)as TxnDate
		,CONVERT(char(5), DATEADD(MINUTE, QB_Total_Minutes, ''), 114) as Hrs
		,case when Is_Billable=1 then 'Yes' else 'No' end as IsBillable
		,case when Is_Billed=1 then 'Yes' else 'No' end  as IsBilled
		,count(0) over() as TotalCount from QuickBookTimesheetMaster QBTM with(nolock)
		inner join EmploymentMaster EM with(nolock) on em.QB_Employee_Id=QBTM.QB_Employee_Id
			where EM.CandidateID=@CandidateID
			Order by EM.CandidateID
			OFFSET @firstRecord rows
			FETCH NEXT @pageSize rows only Option (recompile);
	
	
	
	 SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling 
	END CATCH;
END

GO

