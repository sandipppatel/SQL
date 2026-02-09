

    CREATE VIEW [dbo].[vw_RequirementDetailforforecast]
    AS
     
		  SELECT RM.RequirementID,
                    --REPLACE(RM.RequirementDuration, 'Perm', 'Permanent') AS RequirementDuration,
                    JTM.JobTitleText,
                    --COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, '') AS RequirementAddress,
                    JT.JobTypeText,
				RD.CreatedDate AS PostedDate,
                    CM.CityName,
                    SM.StateName,
				ZCM.ZIPCode,
				CLM.ClientName,
				CTM.CategoryShortName,
                    COUNT(1) OVER() AS TotalCount

             FROM  RequirementMaster RM WITH (NOLOCK) 
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                  INNER JOIN JobTypeMaster JT WITH (NOLOCK) ON JT.JobTypeID = RM.JobTypeID
                  LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                  LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                  LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                  LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
                  LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
                  LEFT OUTER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientId
			   LEFT OUTER JOIN CategoryMaster CTM WITH(NOLOCK) ON CTM.CategoryID = RM.CategoryID

GO

