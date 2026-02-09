CREATE PROCEDURE [Beta_usp_Report_Client_Process]
/*
Author: Haresh Kyada
Created On :06-04-2021
Parameters : Exec Beta_usp_Report_Client_Process   1,20,'01/01/2020','03/31/2020',0,1
DECLARE 
*/
@PageNo INT = 1
,@PageSize INT = 20
,@StartDate DATETIME =   NULL ---'2017-06-05'
,@EndDate DATETIME =  NULL --- '2017-06-10'
,@ClientID INT = 0
,@CompanyID TINYINT=0
 AS
BEGIN
	BEGIN TRY		
		
		declare @cnt int = 1, @firstRecord int = 0
		SET @firstRecord = (@pageNo - 1) * @pageSize  
				
		IF (@StartDate IS NULL)
			BEGIN
				SET @StartDate = GETDATE();
			END
			
		IF (@EndDate IS NULL)
			BEGIN
				SET @EndDate = GETDATE();
			END

		IF @ClientID=0
			BEGIN
				SET @ClientID=NULL
			END
		SELECT cm.ClientName,CPM.ProcessID,CPM.ProcessName as ProccessName,CSPM.SubProcessID,CSPM.SubProcessName as SubProccessName
		,cTxn.CreatedDate
		,cTxn.ModifiedDate
		,cby.DisplayUserName as CreatedBy
		,mby.DisplayUserName as ModifiedBy			
		,CSPM.HeadSubProcessID,
		CSPM.SubProcessViewName
		,CM.CreatedDate as ClientCreatedDate
		,CM.ClientID
		,COUNT(0) OVER() AS TotalCount  			
        FROM CheckListSubProcessMaster CSPM WITH(NOLOCK) 
        INNER JOIN CheckListProcessTXN cTxn WITH(NOLOCK)
			ON CSPM.SubProcessID=cTxn.CheckListSubProcessID
        INNER JOIN CheckListProcessMaster CPM WITH(NOLOCK)
			ON CSPM.ProcessID=CPM.ProcessID
        inner join ClientMaster CM with(nolock)
			on cm.ClientID=cTxn.ClientID
		left join usermaster cby with(nolock)
			on cby.UserID=cTxn.CreatedBy
        left join usermaster mby with(nolock)
            on mby.UserID=cTxn.ModifiedBy
			
		WHERE CPM.CompanyID=@CompanyID 
			AND CM.ClientID=ISNULL(@ClientID,CM.clientID)
			--AND SubProcessViewName is not null
			AND CAST(cTxn.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
			ORDER BY CM.ClientName, CPM.ProcessID	ASC			
			
			OFFSET @firstRecord Rows
			Fetch NEXT @PageSize Rows Only Option (recompile);
		
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

