--use sourcepros

CREATE PROCEDURE [Beta_Usp_Career_RequirementListingByJobAlertID] 

/*
	Author		:	Apeksha Patel 
	Created date	:	13-May-2020
	Description	:	List Of open requirements to display in career.rangam.com by JobAlertMaster ID
 	Parameters	:	EXEC	 [dbo].[Beta_Usp_Career_RequirementListingByJobAlertID]

	Modified By Sweta Rana - 29 March 2023
	Added new condition IsDisplayOnRangamSite=1 in the checked true CAB 9252

*/

--DECLARE 
@PageNo           INT = 1,
@PageSize         INT = 20,
@JobAlertMasterID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @FirstRec INT, @SCNT INT= 1, @IsZipCode INT= 0;
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;
             SELECT RM.RequirementID,
                    RequirementJobDescription,
                    REPLACE(RM.RequirementDuration, 'Perm', 'Permanent') AS RequirementDuration,
                    JTM.JobTitleText,
                    COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, '') AS RequirementAddress,
                    JT.JobTypeText,
                    CONCAT(FORMAT(RD.CreatedDate, 'dd'), +' '+FORMAT(RD.CreatedDate, 'MMM')) AS PostedDate,
                    COUNT(1) OVER() AS TotalCount,
                    CM.CityName,
                    SM.StateName,
					
						(CASE WHEN (RM.IsRemoteLocation = 1 AND RRW.IsStartRemoteDueToCovid = 1 )
						then
						(COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateName+' ', '')) +   ' (Temporary Remote)'
						WHEN RM.IsRemoteLocation = 1 then ISNULL(CCM.CountryShortName,'US') +'-Remote'
						ELSE
						COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateShortName+' ', '')+COALESCE(CCM.CountryShortName+' ', '')
						END)
						as LocationForJobTitle
             FROM JobAlertTxn JAT WITH (NOLOCK)
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = JAT.RequirementID
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                  INNER JOIN JobTypeMaster JT WITH (NOLOCK) ON JT.JobTypeID = RM.JobTypeID
                  LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                  LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                  LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                  LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
                  LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
				  LEFT JOIN [RequirementRemoteWork] RRW WITH (NOLOCK) ON RM.RequirementID=RRW.RequirementID
				   LEFT OUTER JOIN CountryMaster CCM WITH (NOLOCK) ON SM.CountryID = CCM.CountryID
             WHERE JAT.JobAlertMasterID = @JobAlertMasterID
			 AND IsDisplayOnRangamSite=1 -- Added to display req if this flag is set true
             ORDER BY RM.RequirementID DESC
             OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY
             OPTION(RECOMPILE);
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

