
CREATE PROCEDURE [Usp_SC_Get_DelegateTimesheet]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 23-04-2022
-- Description:	Get delegate timesheet information
-- EXEC Usp_SC_Get_DelegateTimesheet 6478
-- ============================================= 
@UserID INT = 0
,@PageNo INT=1
,@pageSize INT=10
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			TDT.UserID,
			UM.DisplayUserName,
			UM.UserEmail,
			CASE WHEN TDT.IsDelegateAssign = 1 THEN NULL ELSE DUT.StartDate END AS StartDate,
			CASE WHEN TDT.IsDelegateAssign = 1 THEN NULL ELSE DUT.EndDate END AS EndDate,			
			CASE WHEN CAST(DUT.EndDate AS DATE) < CAST(GETDATE()  AS DATE) THEN 1 ELSE TDT.IsDelegateAssign END AS IsDelegateAssign,
			ISNULL(UM.WorkPhone,UM.CellPhone) AS PhoneNumber,
			ApproverID = TDT.DelegateUserID
		FROM TimesheetDelegateUserTxn TDT WITH(NOLOCK)
		INNER JOIN UserMaster UM  WITH(NOLOCK) ON UM.UserID = TDT.DelegateUserID
		LEFT Join DelegateUserDateTxn DUT WITH(NOLOCK) ON DUT.TimesheetDelegateUserTxnID = TDT.TimesheetDelegateUserTxnID			 
			WHERE TDT.UserID = @UserID
			AND DUT.ISActive = 1
		ORDER BY DUT.DelegateUserDateTxnID DESC
 
	 IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = COUNT(0)						
				FROM TimesheetDelegateUserTxn TDT WITH(NOLOCK)
				INNER JOIN UserMaster UMO  WITH(NOLOCK) ON UMO.UserID = TDT.CreatedBy				
				WHERE TDT.UserID = @UserID
			END

		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT 
			TDT.UserID,
			UM.DisplayUserName,
			UM.UserEmail,
			ApproverID = DUT.DelegateUserID,
			DUT.StartDate AS StartDate,
			DUT.EndDate AS EndDate,
			TDT.IsDelegateAssign,
			ISNULL(UM.WorkPhone,UM.CellPhone) AS PhoneNumber,
			DUT.IsActive,
			UMO.DisplayUserName As UserName,
			ISNULL(DUT.ModifiedDate,DUT.CreatedDate) AS DelegatedOn			
			,COUNT(0) OVER () AS TotalCount
		FROM TimesheetDelegateUserTxn TDT WITH(NOLOCK)
		INNER JOIN UserMaster UMO  WITH(NOLOCK) ON UMO.UserID = TDT.CreatedBy
		LEFT Join DelegateUserDateTxn DUT WITH(NOLOCK) ON DUT.TimesheetDelegateUserTxnID = TDT.TimesheetDelegateUserTxnID			 
		INNER JOIN UserMaster UM  WITH(NOLOCK) ON UM.UserID = DUT.DelegateUserID
			 WHERE TDT.UserID = @UserID
		ORDER BY DUT.DelegateUserDateTxnID DESC
		OFFSET @firstRecord ROWS
		FETCH NEXT @pageSize ROWS ONLY

		OPTION (RECOMPILE);		 
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

