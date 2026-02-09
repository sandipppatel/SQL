CREATE VIEW [dbo].[Beta_Vw_TotalHiredCandidateList]
 AS
 			 --DECLARE @StartDate DATETIME = '2023-01-01', @EndDate DATETIME = '2023-12-31'
			 

			--SELECT   Year(OAM.CreatedDate) Year, S.CandidateID, RM.RequirementID, CM.ClientName, ram.StateName as State, ram.CityName AS City, ram.Latitude, ram.Longitude, ram.ZIPCode,
			--OAM.CreatedDate as EmploymentStartDate, OAM.CreatedDate as EmploymentEndDate
			--,ctmst.CategoryName
			 
			--FROM Selection S WITH (NOLOCK)
			--INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
			--INNER JOIN SingleSelection SS WITH (NOLOCK) on ss.SelectionID=Ms.SelectionID
			--LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
			--LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
			--LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
			--INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
			--INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = RM.ClientID
			--LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = RM.RequirementID
			--LEFT JOIN [Beta_vw_AddressDetail] ram WITH (NOLOCK) ON ram.AddressID = rl.AddressID
			--LEFT OUTER JOIN CategoryMaster Ctmst WITH(NOLOCK) ON RM.CategoryID  = Ctmst.CategoryID
			--LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
			--LEFT OUTER JOIN StatusMaster SM1 WITH (NOLOCK) ON SM1.StatusID = RST.StatusID
			--WHERE SS.ActionID = 7
			--	AND Ms.ActionTaken = 7
			--	AND HSM.HiringStatusID = 1 
			--	and SM1.StatusID not in (5,7,8,10,12,13)
			-- AND RM.ClientID <> 110

			--UNION 

			SELECT  Year(oam.OfferAcceptedStartDate) Year, S.CandidateID, RM.RequirementID, CM.ClientName, ram.StateName as State, ram.CityName AS City, ram.Latitude, ram.Longitude, ram.ZipCode,
			isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS EmploymentStartDate ,oam.OfferAcceptedEndDate AS EmploymentEndDate 
			,ctmst.CategoryName,
			ram.CountryName
			FROM Selection S WITH (NOLOCK)
			INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
			INNER JOIN SingleSelection SS WITH (NOLOCK) on ss.SelectionID=Ms.SelectionID
			INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
			INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
			INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
			INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
			LEFT JOIN EmploymentProjectStatusDetail EPS WITH (NOLOCK) ON EPS.EmploymentOATXNID = EOAT.EmploymentOATXNID
			INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
			INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = RM.ClientID
			LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = RM.RequirementID
			LEFT JOIN [Beta_vw_AddressDetail] ram WITH (NOLOCK) ON ram.AddressID = rl.AddressID
			LEFT OUTER JOIN Employment E WITH (NOLOCK) on EOAT.EmploymentOATXNID = E.EmploymentOATXNID
			LEFT OUTER JOIN CategoryMaster Ctmst WITH(NOLOCK) ON RM.CategoryID  = Ctmst.CategoryID
			LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
			LEFT OUTER JOIN StatusMaster SM1 WITH (NOLOCK) ON SM1.StatusID = RST.StatusID
			WHERE  HSM.HiringStatusID = 2 
			AND SS.ActionID =  7 								
			AND Ms.ActionTaken = 7	
			AND RM.ClientID <> 110
			and Ms.CompanyID = 1
			--AND CAST( isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS DATE) 
			--			BETWEEN  CAST(ISNULL(@StartDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)
			--			AND CAST(ISNULL(@EndDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)	
			and SM1.StatusID not in (5,7,8,10,12,13)

GO

