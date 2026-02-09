
CREATE PROCEDURE [Usp_SC_GetAll_FeatureRequirement]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 26-08-2021
-- Description:	Get Feature Requirements by Clients
-- EXEC Usp_GetAll_FeatureRequirement 2237
-- Update by: Nevish on 3rd January, 2023 -> Only show jobs which are Min and Max Pay Rate grater than 0
/*===========================================================================
--Restructure by :  Nevish Jariwala
--Restructure by :  19/Jan/2023
--Purposed : Show salary only on location which have california low
=========================================================================*/
-- =============================================
@ClientID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	CREATE TABLE #LocationSalaryTxnData (
		RequirementID INT, IsSalaryVisible BIT
	);
	Insert into #LocationSalaryTxnData
		SELECT RM.RequirementID, ISNULL(LST.IsSalaryVisible,0) AS IsSalaryVisible
		FROM RequirementMaster RM WITH(NOLOCK)
		INNER JOIN vw_RequirementLocation ReqL WITH(NOLOCK) ON ReqL.RequirementID = RM.RequirementID
		LEFT OUTER JOIN LocationSalaryTxn LST WITH(NOLOCK) ON LST.CountryID = ReqL.CountryID AND LST.StateID = ReqL.StateID	
			AND ((LST.CityID = 0 AND 1=1) OR (LST.CityID > 0 AND LST.CityID = ReqL.CityID))
			AND IsSalaryVisible = 1;

	SELECT
		 RM.RequirementID
		,RM.RequirementCode
		,CAST(ISNULL(RM.IsNationwide, 0) AS BIT) AS IsNationwide
		,ISNULL(RM.RemoteOptionTypeID, 0) AS RemoteOptionTypeID
		,(CASE
			WHEN ROTM.DisplayText = 'Yes' THEN 'Remote'
			WHEN ROTM.DisplayText = 'Possible' THEN 'Possibly remote'
			WHEN ROTM.DisplayText = 'Temporary' THEN 'Temporarily remote'
			WHEN ROTM.DisplayText = 'Partial' THEN 'Partially remote'
			ELSE ''
		END) AS RemoteOptionTypeName
		,CM.CityName
		,SM.StateName
		,COALESCE(CM.CityName + ', ', '') + COALESCE(SM.StateShortName + ' ', '') + ISNULL(ZCM.ZIPCode, '') AS RequirementAddress
		,JT.JobTitleText
		,RD.CreatedDate
		,RM.RequirementOpenDate
		,CASE
			WHEN RM.JobTypeID = 5 THEN 'Permanent'
			ELSE ISNULL(RM.RequirementDuration, '0')
		END AS RequirementDuration
		,RR.BillRateFromClient
		,RR.PayRateToCandidate
		,RM.RequirementCloseTentativeDate
		,RM.RequirementJobDescription
		,REPLACE(REPLACE(REPLACE(dbo.Udf_SC_StripHTML(RM.RequirementJobDescription), '&amp;', ''), '&nbsp;', ''), '\r\n', '') AS RequirementJobDescriptionText
		,UPPER(ISNULL(NULLIF(RST.RequirementShiftTimingFrom, '') + ' To ' + RST.RequirementShiftTimingTo, '')) AS ShiftTimeOne
		,UPPER(ISNULL(NULLIF(RST.RequirementSecondShiftTimingFrom, '') + ' To ' + RST.RequirementSecondShiftTimingTo, '')) AS ShiftTimeTwo
		,UPPER(ISNULL(NULLIF(RST.RequirementThirdShiftTimingFrom, '') + ' To ' + RST.RequirementThirdShiftTimingTo, '')) AS ShiftTimeThree 
		,CTM.CategoryName
		,CASE
			WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 12 THEN CONVERT(VARCHAR(20), RM.CreatedDate, 107)
			WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 8 THEN '8 Month ago'
			WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 6 THEN '6 Month ago'
			WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 4 THEN '4 Month ago'
			WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 2 THEN '2 Month ago'
			WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 1 THEN '1 Month ago'
			WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 15 THEN '15 Days ago'
			WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 7 THEN '7 Days ago'
			WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 1 THEN '1 Days ago'
			WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) <= 1 THEN 'Today'
		END AS JobPostDuration
		,ISNULL(UM.DisplayUserName, 'SourceAbled Team') AS DisplayUserName
		,ISNULL(UM.UserEmail, 'contact@sourceabled.com') AS UserEmail
		,CASE
			WHEN ISNULL(UM.CellPhone, UM.WorkPhone) IS NULL THEN CONCAT('908-704-8843 ', 'X', LTRIM(STR(ISNULL(UM.Extension, '124'))))
			ELSE ISNULL(UM.CellPhone, UM.WorkPhone)
		END Mobile
		,(SELECT
				URLName
			FROM dbo.WebsiteURL
			WHERE URLID = 2)
		+ LTRIM(STR(RM.RequirementID)) AS ShareUrl
		,CM.CityName AS RequirementCityName
		,SM.StateShortName AS RequirementState
		,ZCM.ZIPCode AS RequirementZipcode  
		,CAST(ISNULL(RPT.IsSearchPriority, 0) AS BIT) AS IsPriority
		,ISNULL(LST.IsSalaryVisible,0) AS IsSalaryVisible
	FROM RequirementMaster RM 
		LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
		LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
		LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
		LEFT OUTER JOIN CityMaster CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
		LEFT OUTER JOIN StateMaster SM WITH (NOLOCK) ON CM.StateID = SM.StateID
		LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
		LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
		LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID   
		LEFT OUTER JOIN CategoryMaster CTM WITH (NOLOCK) ON CTM.CategoryID = RM.CategoryID
		LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
		LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON RUT.TeamLead = UM.UserID
		LEFT OUTER JOIN CompanyMaster COM WITH (NOLOCK) ON COM.CompanyID = UM.CompanyID
		LEFT OUTER JOIN RemoteOptionTypeMaster ROTM WITH (NOLOCK) ON ROTM.RemoteOptionTypeID = RM.RemoteOptionTypeID 
		LEFT OUTER JOIN RequirementPriorityTxn RPT WITH (NOLOCK) ON RM.RequirementID = RPT.RequirementID
		INNER JOIN RequirementStatusTxn RSTXn  WITH (NOLOCK) ON RM.RequirementID = RSTXn.RequirementID
		LEFT JOIN (SELECT RST.RequirementID,RequirementShiftTimingID=MIN(RequirementShiftTimingID)  FROM RequirementShiftTimings RST WITH (NOLOCK) 
		 			GROUP BY RST.RequirementID				
			)ShiftTime ON ShiftTime.RequirementID=RM.RequirementID
		LEFT JOIN RequirementShiftTimings RST WITH (NOLOCK) ON RST.RequirementShiftTimingID = ShiftTime.RequirementShiftTimingID		
		LEFT OUTER JOIN #LocationSalaryTxnData LST WITH (NOLOCK) ON LST.RequirementID = RM.RequirementID
	WHERE 
		RSTXn.StatusID IN (1, 7, 14, 18, 19) 
		AND (@ClientID > 0 AND RM.ClientID = @ClientID OR @ClientID = 0 AND 1 = 1) 
		AND RPT.IsSearchPriority = 1 
		AND ((LST.RequirementID IS NULL AND 1 = 1) OR 
					(LST.RequirementID IS NOT NULL AND RR.MinPayRate > 0 AND RR.MaxPayRate > 0));
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

