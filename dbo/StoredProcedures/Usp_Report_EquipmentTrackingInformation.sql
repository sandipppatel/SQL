

CREATE PROCEDURE [Usp_Report_EquipmentTrackingInformation] 
/*
	Author		:	Nehal T
	Update date	:	08-Apr-2017
	Description	:	Get Equipment Information Tracking Report details ................... 				
	Parameters	:	Exec [Usp_Report_EquipmentTrackingInformation] 1, 50, '2015-01-01 00:00:00.000', '2018-12-01 00:00:00.000' 	
*/
--Declare
	@PageNo INT = 1
	,@PageSize INT = 20
	,@StartDate DATETIME = NULL -- '2016-01-01 00:00:00.000'
	,@EndDate DATETIME = NULL -- '2016-12-01 00:00:00.000'
AS       
BEGIN          
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		
		IF @PageSize IS NULL
			SET @PageSize = 20

		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize 
		
		IF (@StartDate IS NULL)
			BEGIN
				SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
			END
			
		IF (@EndDate IS NULL)
			BEGIN
				SET @EndDate = GETDATE();
			END

		SELECT  
			ROW_NUMBER() OVER (ORDER BY Ss.SelectionID ASC) AS 'Rownum'
			,CM.CandidateID
			,CandidateName=ISNULL(nullif(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),''),cm.Email)
			,CLI.ClientName
			,RM.RequirementID
			,RM.RequirementCode
			,JTM.JobTitleText
			,EmploymentStartDate=CONVERT(VARCHAR(15),E.EmploymentStartDate,101)
			,EmploymentEndDate=CONVERT(VARCHAR(15),enddate.EmploymentExpectedEndDate,101)
			,CAST (ETI.IsEquipmentNeeded AS INT) as IsEquipmentNeeded
			,ETI.EquipmentDetail			
			,COUNT(1) over() as TotalCount
		FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
			INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
				ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
			INNER JOIN OfferAcceptedMaster oam WITH(NOLOCK)					
						on oTxn.OfferAcceptedID=oam.OfferAcceptedID
			INNER JOIN MultipleSelection MS WITH(NOLOCK) 
				ON MS.MultipleSelectionID=oTxn.MultipleSelectionID
					AND MS.ActionTaken=7
			INNER JOIN Selection SS WITH(NOLOCK)
				ON SS.SelectionID=MS.SelectionID

			INNER JOIN CandidateMaster CM WITH(NOLOCK)
				ON CM.CandidateID=SS.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON RM.RequirementID=SS.RequirementID
			INNER JOIN ClientMaster CLI WITH(NOLOCK)
				ON CLI.ClientID=RM.ClientID
			INNER JOIN JobTitleMaster JTM WITH(NOLOCK) 
				ON JTM.JobTitleID = RM.JobTitleID

			INNER JOIN Employment E WITH(NOLOCK)
				ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID
		-------------Equipment Tracking Information JOIN-------------------
			LEFT JOIN HiringBackgroundAndDrugCheck hbcd WITH(NOLOCK)
						on oam.OfferAcceptedID=hbcd.OfferAcceptedID
			LEFT JOIN EquipmentTrackingInformation ETI WITH (NOLOCK)
						on ETI.BackgroundAndDrugCheckID = hbcd.BackgroundAndDrugCheckID
		------------------------------------------------------------------
			INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
				ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
			LEFT OUTER JOIN (
						SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
							RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
							FROM EmploymentEnd
						) enddate ON enddate.EmploymentOATXNID = eoTxn.EmploymentOATXNID AND destrank=1					
		WHERE
		------------------------Modified by Nehal T - 07/17/2017-------------------- 
		--EPSD.EmploymentProjectStatusMasterID = 1
			--AND 
			E.ModifiedDate >=@StartDate
		----------------------------------------------------------------------------
			AND E.ModifiedDate<=@EndDate
			AND ETI.IsEquipmentNeeded = 1
		Order by CM.CandidateID
		--OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY
         --    OPTION(RECOMPILE);
SET NOCOUNT OFF;
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END

GO

