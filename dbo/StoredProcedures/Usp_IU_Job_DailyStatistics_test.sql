


CREATE PROCEDURE [Usp_IU_Job_DailyStatistics_test]
/*  
--=============================================
--	Author		: Sandip Patel
--	Created On	: 27/08/2021
--	Description	: Previous day statistics records saved to physical table 'DailyStatistics'
     Parameters	: EXEC  [dbo].[Usp_IU_Job_DailyStatistics_test] @UserID = 1486
=============================================
*/
 @UserID INT  = 0
AS
     BEGIN
         BEGIN TRY

             SET NOCOUNT ON;
			 DECLARE @DisplayUserName VARCHAR(150) = '';
			 SELECT @DisplayUserName = DisplayUserName FROM USERMASTER WITH(NOLOCK) WHERE UserID = @UserID

 ;WITH Selects AS (
					SELECT d.userID, isnull(@UserID,ParentUserID) as ParentUserID
					FROM    UserReportAuthority d
					WHERE   d.UserID = isnull(@UserID,d.userID) 
					UNION ALL
					SELECT  t.UserID, CASE when t.ParentUserID <> @userID THEN @userID ELSE  isnull(@UserID,t.ParentUserID) END
					FROM    UserReportAuthority t INNER JOIN
							Selects s ON t.ParentUserID = s.userID and 
							((@UserID IS  NULL AND t.CompanyID=0) OR (@UserID IS NOT NULL AND t.CompanyID=1))
			), ReqAssin as (
			 SELECT RAT.RequirementID,	Selects.UserID, UM2.DisplayUserName,	RequirementAssignDate, Selects.ParentUserID, par.DisplayUserName ParentUserName
                 FROM RequirementAssignTxn RAT WITH (NOLOCK)
					Inner join Selects WITH(NOLOCK) ON RAT.UserID = Selects.UserID
					Inner join UserMaster UM2 WITH(NOLOCK) ON UM2.UserId  = RAT.UserID
					Inner join UserMaster par WITH(NOLOCK) ON par.UserId  = Selects.ParentUserID
                 WHERE RAT.CompanyID = 1
                       AND rat.IsRequirementAssignedActive = 1
				 )
			 
			SELECT *
			FROM ReqAssin where (DisplayUserName = @DisplayUserName OR ParentUserName = @DisplayUserName)
and CAST(RequirementAssignDate as date) between CAST('2021-08-01' as date ) and CAST('2021-08-07' as date)





             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

