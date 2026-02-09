



CREATE PROCEDURE [Beta_usp_Maps_Requirement] 
/*
	Author		:	Haresh 
	Created date:	07/01/2020
	Description	:	List Of open requirement to display in Maps
 	Parameters	:	EXEC	 [dbo].[Beta_usp_Maps_Requirement]
							@JobTitleID = NULL,
							@StateID = NULL							

*/
@JobTitleID INT=0
,@StateID int=0
,@CompanyID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		
		
		DECLARE @SCNT int = 1
		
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
			and CompanyID=@CompanyID
			Union all

			SELECT RST.RequirementID ---, RD.ModifiedDate, rm.CreatedDate
			FROM RequirementStatusTxn RST WITH(NOLOCK) 
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
				INNER JOIN RequirementDates RD WITH(NOLOCK) ON RD.RequirementID = RM.RequirementID
			WHERE StatusID = 6 and isnull(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -15, GETDATE())
			and RST.CompanyID=@CompanyID
		--==========================================================
		--By Location
		--==========================================================
		IF @StateID IS NOT NULL and @StateID<>''
		BEGIN
			INSERT #BasicSearchRequirement

			SELECT DISTINCT RM.RequirementID
			FROM RequirementMASter RM WITH(NOLOCK)
			INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
			LEFT OUTER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID
			LEFT OUTER JOIN AddressMASter AM WITH(NOLOCK) ON RL.AddressID = AM.AddressID
			LEFT OUTER JOIN ZIPCodeMASter ZCM WITH(NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
			LEFT OUTER JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = ZCM.CityID
			LEFT OUTER JOIN StateMaster SM WITH(NOLOCK) ON SM.StateID= CM.StateID
			Where SM.StateID=@StateID
				and RM.CompanyID=@CompanyID
			set @SCNT = @SCNT+1
		END
		--==========================================================
			--==========================================================
		--By Jobtitle and Keywords
		--==========================================================
		IF @JobTitleID IS NOT NULL and @JobTitleID<>0
		BEGIN
			INSERT #BasicSearchRequirement
			
			SELECT DISTINCT RM.RequirementID
			FROM RequirementMASter RM WITH(NOLOCK)
			INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
			WHERE RM.JobTitleID=@JobTitleID
			and RM.CompanyID=@CompanyID
			set @SCNT = @SCNT+1
		END;


		--==========================================================
		--==========================================================
		--Final Compare
		--==========================================================
		;with CTE as(
 			Select  row_number() over(partition by RequirementID  Order by  RequirementID) RN, RequirementID
			from #BasicSearchRequirement
		)

		insert into #TempRequirementIDs			
		Select  CTE.RequirementID from CTE  where RN=@SCNT
		
		select	RM.RequirementID
		,RM.RequirementCode
		,coalesce(CM.CityName+',', '')+ coalesce(SM.StateShortName+',', '') + isnull(ZCM.ZIPCode, '') AS RequirementAddress
		,JT.JobTitleText
		,zcm.Latitude
		,zcm.Longitude
		,COUNT(RM.RequirementID) Over() as TotalCount
		FROM #TempRequirementIDs bsm 
			INNER JOIN RequirementMASter RM WITH (NOLOCK) on bsm.RequirementID=rm.RequirementID
			LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
			LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
			LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
			LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
			LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
			LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID 
			where ZCM.ZIPCode is not null
		ORDER BY bsm.RequirementID DESC
			
	--drop table
		drop Table #BasicSearchRequirement
		drop Table #TempRequirementIDs
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

