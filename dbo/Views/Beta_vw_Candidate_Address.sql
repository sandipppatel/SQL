--/****** Object:  View [dbo].[Beta_vw_Candidate_All_Detail]    Script Date: 2/22/2021 7:29:21 AM ******/
--SET ANSI_NULLS ON
--GO

--SET QUOTED_IDENTIFIER ON
--GO







CREATE VIEW [dbo].[Beta_vw_Candidate_Address]
AS
     SELECT cand.CompanyID,
            cand.CandidateID,
            AD.Address1,
            AD.Address2,
            ZM.ZIPCodeID,
            ZM.ZIPCode,
            CITYM.CityID,
            CITYM.CityName,
            SM.StateID,
            SM.StateName,
            SM.StateShortName,
            CM.CountryName,
            CM.CountryShortName,
            ZM.Latitude,
            ZM.Longitude,
            AD.AddressID,
		  (CASE
                 WHEN AD.Address1 IS NULL
                 THEN ''
                 ELSE AD.Address1+','
             END)+(CASE
                       WHEN CITYM.CityName IS NULL
                       THEN ''
                       ELSE CITYM.CityName+','
                   END)+(CASE
                             WHEN SM.StateShortName IS NULL
                             THEN ''
                             ELSE SM.StateShortName+','
                         END)+(CASE
                                   WHEN ZM.ZIPCode IS NULL
                                   THEN ''
                                   ELSE ZM.ZIPCode
                               END) AS FullAddress,
            CITYM.CityName+','+SM.StateShortName+','+CM.CountryShortName AS MainAddress,
            CITYM.CityName+','+SM.StateShortName+' '+ZM.ZIPCode AS BaseAddress,
		  CM.CountryID
		   
     FROM dbo.CandidateMaster cand WITH (NOLOCK)
          INNER JOIN dbo.CandidateContactTxn cct WITH (NOLOCK) ON CCT.CandidateID = cand.CandidateID
          INNER JOIN dbo.AddressMaster AS AD WITH (NOLOCK) ON  AD.AddressID = cct.AddressID 
		INNER JOIN dbo.ZIPCodeMaster AS ZM WITH (NOLOCK)  ON AD.ZIPCodeID = ZM.ZIPCodeID 
		INNER JOIN dbo.CityMaster AS CITYM WITH (NOLOCK)  ON CITYM.CityID = ZM.CityID 
		INNER JOIN dbo.StateMaster AS SM WITH (NOLOCK)  ON SM.StateID = CITYM.StateID 
		INNER JOIN dbo.CountryMaster AS CM WITH (NOLOCK)  ON CM.CountryID = SM.CountryID

GO

