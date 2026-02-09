CREATE PROCEDURE [Beta_usp_Report_ConsultantInsuranceDetails]
/*
Author: Shailesh Desai
Created On : 15-02-2021
Parameters : Exec Beta_usp_Report_ConsultantInsuranceDetails   1,20,'01/01/2020','03/31/2020',0,1
DECLARE 
*/
@PageNo INT = 1
,@PageSize INT = 20
,@StartDate DATETIME =   NULL ---'2017-06-05'
,@EndDate DATETIME =  NULL --- '2017-06-10'
,@InsuranceTypeID INT = 0
,@OnlyDecline BIT = 0
,@CompanyID TINYINT=0
,@InHouse TINYINT=0

 AS
BEGIN
	BEGIN TRY		
		
		declare @cnt int = 1, @firstRecord int = 0
		SET @firstRecord = (@pageNo - 1) * @pageSize  
		
		IF (@InsuranceTypeID IS NULL OR @InsuranceTypeID = '' OR @InsuranceTypeID = 0)
			BEGIN
				SET	@InsuranceTypeID = 0;
			END
				
		IF (@StartDate IS NULL)
			BEGIN
				SET @StartDate = GETDATE();
			END
			
		IF (@EndDate IS NULL)
			BEGIN
				SET @EndDate = GETDATE();
			END


			IF(@OnlyDecline = 1)
				BEGIN
					SELECT ITM.InsuranceName AS [Group]
					,CASE WHEN CPT.IsEnrollorDecline > 0 THEN InsuranceName ELSE 'Declined' END AS InsuranceName
					,CPT.CreatedDate
					,CPT.CreatedDate AS InsuranceCreatedDate
					,'E' AS EmployeeorDependent
					,'' AS DependentSSN
					,HIM.HealthInsuranceName
					,OAM.OfferAcceptedStartDate
					,CM.SSN
					,CM.LastName
					,CM.FirstName
					,CM.CandidateID
					,ISNULL(nullif(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),''),CM.Email) AS CandidateName
					,CM.MiddleName
					,CM.Prefix				
					,CM.Email
					,CM.Home
					,CM.Work
					,CM.Mobile
					,'' AS Relationship
					,CM.Birthdate
					,'' AS [SUBLOC]
					,'' AS SUBREPORTING
					,RM.RequirementID
					,RM.RequirementCode
					,ISNULL(am.Address1, '') AS 'Address1'
					,ISNULL(am.Address2, '') AS 'Address2'				
					,ISNULL(zm.ZIPCode, '') AS 'ZIPCode'
					,cmm.CityName
					,sm.StateName
					,CNM.CountryName AS County
					,'' AS EFFDATE
					,'' AS TERMDATE
					,'' AS COVERAGETYPEEFFDATE
					,'' AS STUDENTINDICATOR
					,'' AS GAID
					,GM.GenderText AS Gender
					,CLM.ClientName
					,COUNT(0) OVER() AS TotalCount  
					,@InHouse as InHouseSearch
				From CandidatePlanTxn CPT WITH(NOLOCK)				
				LEFT JOIN InsurancePlan IP WITH(NOLOCK) ON IP.InsurancePlanID = CPT.InsurancePlanID
				LEFT JOIN InsuranceTypeMaster ITM  WITH(NOLOCK) ON ITM.InsuranceTypeID = IP.InsuranceTypeID
				LEFT JOIN HealthInsuranceMaster HIM  WITH(NOLOCK) ON HIM.HealthInsuranceID = IP.HealthInsuranceID
				INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = CPT.CandidateID
				INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = CPT.SelectionID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
				Inner Join ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID
				INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID=MS.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
				LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK) ON EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID			
				LEFT OUTER JOIN (
					SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate
					FROM EmploymentEnd ED WITH(NOLOCK) 
					WHERE ModifiedDate = (SELECT Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
							WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID 
							GROUP BY ED1.EmploymentOATXNID)
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
					LEFT JOIN Employment E WITH (NOLOCK) on EOTxn.EmploymentOATXNID = E.EmploymentOATXNID						
							LEFT JOIN GenderMaster GM WITH (NOLOCK) ON GM.GenderID=E.GenderID
					LEFT JOIN CandidateContactTxn cct WITH (NOLOCK) ON cct.CandidateID = CM.CandidateID
					  LEFT JOIN AddressMaster am WITH (NOLOCK) ON am.AddressID = cct.AddressID
					  LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) ON zm.ZIPCodeID = am.ZIPCodeID
					  LEFT JOIN CityMaster cmm WITH (NOLOCK) ON cmm.CityID = zm.CityID
					  LEFT JOIN StateMaster sm WITH (NOLOCK) ON sm.StateID = cmm.StateID
					  LEFT JOIN CountryMaster CNM WITH (NOLOCK) ON CNM.CountryID = sm.CountryID
				WHERE CPT.CompanyID = @CompanyID
				AND CAST(CPT.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)			
				AND CPT.InsurancePlanID = 0
				AND ((@InHouse =1 AND CLM.ClientID = 110 ) OR
				(((@Inhouse=0 AND CLM.ClientID <> 0 AND CLM.ClientID <> 110 ))))

				ORDER BY CPT.CreatedDate DESC

				OFFSET @firstRecord Rows
				Fetch NEXT @PageSize Rows Only Option (recompile);
				END
			ELSE
				BEGIN
						SELECT ITM.InsuranceName AS [Group]
						,CASE WHEN CPT.IsEnrollorDecline > 0 THEN InsuranceName ELSE 'Declined' END AS InsuranceName
						,CPT.CreatedDate
						,CPT.CreatedDate AS InsuranceCreatedDate
						,'E' AS EmployeeorDependent
						,'' AS DependentSSN
						,HIM.HealthInsuranceName
						,OAM.OfferAcceptedStartDate
						,CM.SSN
						,CM.LastName
						,CM.FirstName
						,CM.CandidateID
						,ISNULL(nullif(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),''),CM.Email) AS CandidateName
						,CM.MiddleName
						,CM.Prefix				
						,CM.Email
						,CM.Home
						,CM.Work
						,CM.Mobile
						,'' AS Relationship
						,CM.Birthdate
						,'' AS [SUBLOC]
						,'' AS SUBREPORTING
						,RM.RequirementID
						,RM.RequirementCode
						,ISNULL(am.Address1, '') AS 'Address1'
						,ISNULL(am.Address2, '') AS 'Address2'				
						,ISNULL(zm.ZIPCode, '') AS 'ZIPCode'
						,cmm.CityName
						,sm.StateName
						,CNM.CountryName AS County
						,'' AS EFFDATE
						,'' AS TERMDATE
						,'' AS COVERAGETYPEEFFDATE
						,'' AS STUDENTINDICATOR
						,'' AS GAID
						,GM.GenderText AS Gender
						,CLM.ClientName
						,CONVERT(VARCHAR(12),CPA.ActiveDate,101) as ActiveDate
						,COUNT(0) OVER() AS TotalCount  
						,@InHouse as InHouseSearch
					From CandidatePlanTxn CPT WITH(NOLOCK)	
						LEFT JOIN CandidatePlanActive CPA WITH(NOLOCK)		
							ON CPA.CandidatePlanTxnID=CPT.CandidatePlanTxnID		
					LEFT JOIN InsurancePlan IP WITH(NOLOCK) ON IP.InsurancePlanID = CPT.InsurancePlanID
					LEFT JOIN InsuranceTypeMaster ITM  WITH(NOLOCK) ON ITM.InsuranceTypeID = IP.InsuranceTypeID
					LEFT JOIN HealthInsuranceMaster HIM  WITH(NOLOCK) ON HIM.HealthInsuranceID = IP.HealthInsuranceID
					INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = CPT.CandidateID
					INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = CPT.SelectionID
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
					Inner Join ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID
					INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID
					INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID=MS.MultipleSelectionID
					INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
					LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK) ON EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID			
					LEFT OUTER JOIN (
						SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate
						FROM EmploymentEnd ED WITH(NOLOCK) 
						WHERE ModifiedDate = (SELECT Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
								WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID 
								GROUP BY ED1.EmploymentOATXNID)
						) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
						LEFT JOIN Employment E WITH (NOLOCK) on EOTxn.EmploymentOATXNID = E.EmploymentOATXNID						
								LEFT JOIN GenderMaster GM WITH (NOLOCK) ON GM.GenderID=E.GenderID
						LEFT JOIN CandidateContactTxn cct WITH (NOLOCK) ON cct.CandidateID = CM.CandidateID
						  LEFT JOIN AddressMaster am WITH (NOLOCK) ON am.AddressID = cct.AddressID
						  LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) ON zm.ZIPCodeID = am.ZIPCodeID
						  LEFT JOIN CityMaster cmm WITH (NOLOCK) ON cmm.CityID = zm.CityID
						  LEFT JOIN StateMaster sm WITH (NOLOCK) ON sm.StateID = cmm.StateID
						  LEFT JOIN CountryMaster CNM WITH (NOLOCK) ON CNM.CountryID = sm.CountryID
					WHERE CPT.CompanyID = @CompanyID
					AND CAST(CPT.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)					
					AND ((@InsuranceTypeID > 0 and IP.InsuranceTypeID = @InsuranceTypeID)
					OR (@InsuranceTypeID = 0 and 1 = 1))
					AND ((@InHouse =1 AND CLM.ClientID = 110 ) OR
				(((@Inhouse=0 AND CLM.ClientID <> 0 AND CLM.ClientID <> 110 ))))

					ORDER BY CPT.CreatedDate DESC
					OFFSET @firstRecord Rows
					Fetch NEXT @PageSize Rows Only Option (recompile);
				END
		
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

