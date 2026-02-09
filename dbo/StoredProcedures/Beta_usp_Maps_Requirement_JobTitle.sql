


CREATE PROCEDURE [Beta_usp_Maps_Requirement_JobTitle] 
/*
	Author		:	Haresh 
	Created date:	07/01/2020
	Description	:	List Of open requirement to display in Maps
 	Parameters	:	EXEC	 [dbo].[Beta_usp_Maps_Requirement_JobTitle]
										

*/ 
@CompanyID INT=0 	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		
		Create Table #BasicSearchRequirement (RequirementID int)
		create table #TempRequirementIDs (RequirementID int)
		--==========================================================
		--Main Result based on created Date and Requirement Status
		--==========================================================
		
		---- FIRST INSERT ALL OPEN REQUIREMENT 
		---- REQ STATUS OPEN AND OPEN/SLOT OVER - ADDED BY NEHAL T - 05/11/2017

		Insert into #BasicSearchRequirement
			SELECT RequirementID
			FROM RequirementStatusTxn WITH(NOLOCK)
			WHERE StatusID = 1 
			AND CompanyID=@CompanyID
			Union all

			SELECT RST.RequirementID ---, RD.ModifiedDate, rm.CreatedDate
			FROM RequirementStatusTxn RST WITH(NOLOCK) 
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
				INNER JOIN RequirementDates RD WITH(NOLOCK) ON RD.RequirementID = RM.RequirementID
			WHERE StatusID = 6 and isnull(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -15, GETDATE())
			AND RST.CompanyID=@CompanyID
		
		SELECT JT.JobTitleID
		 ,JobTitleText=jt.JobTitleText+'('+ CONVERT(VARCHAR(15), COUNT(0))+')' 
		,COUNT(JT.JobTitleID) Over() as TotalCount
		FROM #BasicSearchRequirement bsm 
			INNER JOIN RequirementMASter RM WITH (NOLOCK) on bsm.RequirementID=rm.RequirementID
			Inner JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID 
			
		GROUP BY JT.JobTitleText,JT.JobTitleID 
		order by count(0)desc
			
	--drop table
		drop Table #BasicSearchRequirement
		drop Table #TempRequirementIDs
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

