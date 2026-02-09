CREATE PROCEDURE [Beta_usp_Report_AgencyCode]
/*
Author		: Haresh Kyada.
Updated On	: 27/04/2020
Description	: Get detail of client Agent Code...
Parameters	: 
	EXEC Beta_usp_Report_AgencyCode 20
*/
@PageNo INT = 1
,@PageSize INT = 20
,@StartDate DateTime=NULL
,@EndDate DATETIME=NULL
,@CompanyID TINYINT = 0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			--IF @PageSize IS NULL
			--BEGIN
			--	SET @PageSize = 20
			--END
			--DECLARE @FIRSTRECORD INT
			--SET @FIRSTRECORD = (@pageNo - 1) * @pageSize 

 
				DECLARE @Pattern NVARCHAR(1000) 

				SET @Pattern = '\b[0-9]{1}[-][0-9]{3}[-][0-9]{4}([A-Z]{1})?' 

				;WITH ClientSubDetail
				as (
				SELECT AgencyCode = (SELECT TOP 1 value 
									 FROM   dbo.Regexpmatches(RM.actualrequirement, @Pattern)), 
					  RM.RequirementID, 
					   RequirementCode, 
					   CM.CategoryName, 					    
					   CED.candidatename              AS EmployeeName, 
					   rcm.CityName, 
					   stateMst.StateName,
					   regionMst.RegionName, 
					   RM.PositionsOpened,
					   JTM.JobTitleText, 					   
					   Format(CED.totalhours, 'N2')                 AS HrsWorked, 
					   RR.BillRateFromClient, 
					   Count(1) 
						 OVER()                       TotalCount,
					   RM.clientid 
					   ,RM.JobTypeID as JobTypeID
				FROM   requirementmaster RM WITH(NOLOCK) 
					   LEFT JOIN categorymaster CM WITH(NOLOCK) 
							  ON RM.categoryid = CM.categoryid 
					   LEFT JOIN requirementlocation RL WITH(NOLOCK) 
							  ON RL.requirementid = RM.requirementid 
					   LEFT JOIN addressmaster ram WITH(NOLOCK) 
							  ON ram.addressid = RL.addressid 
					   LEFT JOIN zipcodemaster rzm WITH(NOLOCK) 
							  ON rzm.zipcodeid = ram.zipcodeid 
					   LEFT JOIN citymaster rcm WITH(NOLOCK) 
							  ON rcm.cityid = rzm.cityid 
					   LEFT JOIN statemaster stateMst WITH(NOLOCK) 
							  ON rcm.stateid = stateMst.stateid 
					   LEFT JOIN regionmaster regionMst WITH(NOLOCK) 
							  ON regionMst.regionid = stateMst.regionid
					   INNER JOIN jobtitlemaster JTM WITH(NOLOCK) 
							   ON RM.jobtitleid = JTM.jobtitleid 
					   LEFT JOIN requirementrate RR WITH(NOLOCK) 
							  ON RM.requirementid = RR.requirementid 
					   LEFT JOIN vw_candidateemployementdetail CED WITH(NOLOCK) 
							  ON CED.requirementid = RM.requirementid 
				WHERE  RM.clientid = 20 
					AND RM.CompanyID=@CompanyID
					AND RM.actualrequirement IS NOT NULL 
					AND RM.actualrequirement <> '' 
				) 
				SELECT	CSD.AgencyCode,
						(SELECT top 1 SC.SubClientDescription
							  from SubClient SC Where PATINDEX('%'+ SC.SubClientCode +'%', CSD.AgencyCode) > 1 ) As AgencyDescription,
						CSD.RequirementID, 
						RequirementCode, 
						CategoryName, 					    
						EmployeeName, 
						CityName, 
						StateName,
						RegionName, 
						PositionsOpened,
						JobTitleText, 					   
						HrsWorked, 
						BillRateFromClient, 
						TotalCount ,
						JobTypeID
				FROM ClientSubDetail CSD 
				ORDER  BY CSD.EmployeeName DESC 
				--OFFSET @FIRSTRECORD ROWS
				--FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);


		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH
END

GO

