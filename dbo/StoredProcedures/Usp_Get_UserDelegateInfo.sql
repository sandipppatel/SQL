

CREATE PROCEDURE [Usp_Get_UserDelegateInfo]
-- =============================================
-- Author: Shailesh Desai
-- Create date	: 13-April-2021
-- Description	: TimesheetDelegateUserTxn for individual User
--Parameters	: Exec [Usp_Get_UserDelegateInfo] '12246'
-- Update : By Vaibhavi Raval on 30 Apr 2021 - To get active data and to get log history
-- =============================================
@UserID INT = 0
AS
     BEGIN
         BEGIN TRY
             
			 SELECT TDT.UserID
					,UM.DisplayUserName
					,UM.UserEmail
					,CASE WHEN TDT.IsDelegateAssign = 1 THEN NULL ELSE DUT.StartDate END AS StartDate
					,CASE WHEN TDT.IsDelegateAssign = 1 THEN NULL ELSE DUT.EndDate END AS EndDate
					--,TDT.IsDelegateAssign
					,CASE WHEN CAST(DUT.EndDate AS DATE) < CAST(GETDATE()  AS DATE) THEN 1 ELSE TDT.IsDelegateAssign END AS IsDelegateAssign
					,ISNULL(UM.WorkPhone,UM.CellPhone) AS Number,
					TDT.DelegateUserID
			 From TimesheetDelegateUserTxn TDT WITH(NOLOCK)
			 Inner Join UserMaster UM  WITH(NOLOCK) ON UM.UserID = TDT.DelegateUserID
			 LEFT Join DelegateUserDateTxn DUT WITH(NOLOCK) ON DUT.TimesheetDelegateUserTxnID = TDT.TimesheetDelegateUserTxnID			 
			 WHERE TDT.UserID = @UserID
			 AND DUT.ISActive = 1
			 ORDER BY DUT.DelegateUserDateTxnID DESC

			 -- History
			 SELECT TDT.UserID
					,UM.DisplayUserName
					,UM.UserEmail
					,DUT.StartDate AS StartDate
					,DUT.EndDate AS EndDate
					,TDT.IsDelegateAssign
					,ISNULL(UM.WorkPhone,UM.CellPhone) AS Number
					,DUT.IsActive
					,UMO.DisplayUserName As UserName
					--,TDT.CreatedDate AS DelegatedOn
					,ISNULL(DUT.ModifiedDate,DUT.CreatedDate) AS DelegatedOn
					,DUT.DelegateUserID
			 From TimesheetDelegateUserTxn TDT WITH(NOLOCK)
			 Inner Join UserMaster UMO  WITH(NOLOCK) ON UMO.UserID = TDT.CreatedBy
			 LEFT Join DelegateUserDateTxn DUT WITH(NOLOCK) ON DUT.TimesheetDelegateUserTxnID = TDT.TimesheetDelegateUserTxnID			 
			 			 Inner Join UserMaster UM  WITH(NOLOCK) ON UM.UserID = DUT.DelegateUserID

			 WHERE TDT.UserID = @UserID
			 ORDER BY DUT.DelegateUserDateTxnID DESC

         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

