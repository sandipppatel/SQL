CREATE VIEW [dbo].[vw_RequirementDetailforHeatMap]
    AS
     
		  SELECT RM.RequirementID,
                    --REPLACE(RM.RequirementDuration, 'Perm', 'Permanent') AS RequirementDuration,
                    JTM.JobTitleText,
                    --COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, '') AS RequirementAddress,
                    JT.JobTypeText,
				CAST(RD.CreatedDate as DATE) AS PostedDate,
                    CM.CityName,
                    SM.StateName,
				ZCM.ZIPCode,
				CLM.ClientName,
				CTM.CategoryShortName,
				ZCM.Latitude,
				ZCM.Longitude

             FROM  RequirementMaster RM WITH (NOLOCK) 
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                  INNER JOIN JobTypeMaster JT WITH (NOLOCK) ON JT.JobTypeID = RM.JobTypeID
                  LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                  INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                  INNER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                  INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                  INNER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
                  INNER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
                  INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientId
			      INNER JOIN CategoryMaster CTM WITH(NOLOCK) ON CTM.CategoryID = RM.CategoryID

GO

