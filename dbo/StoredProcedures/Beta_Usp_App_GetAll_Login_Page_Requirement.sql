

CREATE PROCEDURE [Beta_Usp_App_GetAll_Login_Page_Requirement]
	-- =============================================
	--Author		: Surbhi Yadav
	--Created On	: 1/29/2021
	-- Description	: Get All Record of dbo.CustomerComplainRegister
	--Parameters	: Exec [Beta_Usp_App_GetAll_Login_Page_Requirement] 
	-- =============================================
--DECLARE
@CategoryID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

			;WITH tmp as (SELECT RM.CategoryID,cm.CategoryName
				FROM RequirementStatusTxn RST WITH(NOLOCK)
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
				INNER JOIN CategoryMaster CM WITH(NOLOCK) on cm.CategoryID=rm.CategoryID
				WHERE StatusID  in (1,11) AND RM.CompanyID=1
				
				UNION ALL

				SELECT RM.CategoryID,cm.CategoryName
				FROM RequirementStatusTxn RST WITH(NOLOCK) 
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
					INNER JOIN CategoryMaster CM WITH(NOLOCK) on cm.CategoryID=rm.CategoryID
					INNER JOIN RequirementDates RD WITH(NOLOCK) ON RD.RequirementID = RM.RequirementID
				WHERE ((StatusID = 6 and isnull(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -15, GETDATE())) OR 
			(StatusID = 10 and isnull(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -10, GETDATE())))

			)

			SELECT COUNT(0) TotalCount,CategoryName,CategoryID FROM tmp
			GROUP BY CategoryName,CategoryID
			
			UNION ALL
			select count(0) TotalCount,'View All' AS CategoryName,0 AS CategoryID
			 from
			 (
			 SELECT RM.CategoryID,cm.CategoryName
				FROM RequirementStatusTxn RST WITH(NOLOCK) 
					   INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
					   INNER JOIN CategoryMaster CM WITH(NOLOCK) on cm.CategoryID=rm.CategoryID
					   INNER JOIN RequirementDates RD WITH(NOLOCK) ON RD.RequirementID = RM.RequirementID
				WHERE ((StatusID = 6 and isnull(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -15, GETDATE())) OR 
			(StatusID = 10 and isnull(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -10, GETDATE())))
			 UNION ALL
			 SELECT RM.CategoryID,cm.CategoryName
				FROM RequirementStatusTxn RST WITH(NOLOCK)
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
				INNER JOIN CategoryMaster CM WITH(NOLOCK) on cm.CategoryID=rm.CategoryID
				WHERE StatusID IN (1,11) AND RM.CompanyID=1 
			 ) as tempTotal
			 ORDER BY CategoryName ASC
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

