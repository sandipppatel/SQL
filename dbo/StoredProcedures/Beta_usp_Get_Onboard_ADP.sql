


CREATE PROCEDURE [dbo].[Beta_usp_Get_Onboard_ADP] 
--------------------------------------------------------
--Author		: Haresh Kyada
--Created On	: 6th MAR 2023
--Description	: Offer accepetd for push candidate to ADP
--Parameters	: EXEC  [dbo].[Beta_usp_Get_Onboard_ADP] 1,3096,10934032
--	All consultants that we hire in Puerto Rico use the US Hourly External Consultant template with the Company Code of PAK.  Yes including any salary hires
--	All internal consultants that have Converted to Hired (i.e., not on contract) or are directly hired as a Salary employee use the US Salary Employee template with the Company Code of JAW.-All internal US employees hired under W2 status with salary are processed using this template.
--	All hourly US inhouse consultants or employees use the US Inhouse Hourly Employee template with the Company Code of JAW. All internal US employees hired under W2 status with hourly pay rates are processed using this template.
--	Is the International Employee template for external consultants, inhouse hourly and salary employees? BOTH
--	If not, does another template or templates need to be created for the other cases? Not at this time.
--	Will the Company Code of AMI be used for international external consultants? NO
--	Will another Company Code need to be created for international inhouse employees?  Not at this time
--we are using  this one : '3388768074_1'                     
--     '3388768056_1'                    
--    '3388768091_1'
/*Changed History
Srno		Updated On			Updated by				Purpose
1			07-Sept-2023		Sandip Patel			ADP Template Code Changed
2			08-Sept-2023		Haresh Kyada			ADP Template Code Changed
*/
------------------------------------------------------------
@CompanyID TINYINT=0
,@OfferAcceptedID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		SELECT CM.FirstName
			,CM.LastName
			,CM.MiddleName
			,CM.Email
			,CM.Mobile
			,CM.Home
			,CM.Work 			
			,Birthdate=CONVERT(VARCHAR(10),CM.Birthdate,126)
			,CM.SSN
			,HBDC.ApplicableSSN
			,CAD.AddressID
			,Address1=dbo.RemoveSpecialCharacters(CAD.Address1) --special char is not allowed in ADP(remove special chare before push to adp)
			,Address2=dbo.RemoveSpecialCharacters(CAD.Address2) --special char is not allowed in ADP (remove special chare before push to adp)
			,CAD.ZIPCode
			,CAD.CityName
			,CAD.StateName
			,CAD.StateShortName
			,CAD.CountryName
			,CAD.CountryShortName
			,CAD.FullAddress
			,CAD.MainAddress
			,CAD.BaseAddress
			,CAD.RegionName
			,StartDate=CONVERT(VARCHAR(10),CASE WHEN EMP.EmploymentStartDate IS NULL THEN OAM.OfferAcceptedStartDate ELSE  EMP.EmploymentStartDate  END ,126)
			,OAM.PayRateToCandidate
			,ConsultantWorkEmail=ED.WorkEmail
			,ConsultantWorkPhone=STUFF(STUFF(ED.WorkPhone, 4, 0, '-'), 8, 0, '-')
			,ConsultantWorkFax=STUFF(STUFF(ED.WorkFax, 4, 0, '-'), 8, 0, '-')
			,ConsultantWorkAddressID=ED.AddressID
			,ConsultantWorkLocation=ISNULL(EDA.Address1,REQADD.Address1)
			,ConsultantWorkZipcodeID=ISNULL(EDA.ZIPCodeID,REQADD.ZIPCodeID)
			,ConsultantWorkZipcode=ISNULL(EDA.ZIPCode,REQADD.ZIPCode)
			,ConsultantWorkBaseAddress=ISNULL(EDA.BaseAddress,REQADD.BaseAddress)
			,Gender=CASE WHEN EMP.GenderID=1 Then 'M'
				When EMP.GenderID=2 then 'F'
				END
			,EMP.HumanRaceID
			,OnboardingStatus='inprogress'
			,OnboardingTemplateCode=CASE WHEN RM.ClientID<>110 THEN  
				CASE WHEN CAD.StateID=42 then 
						'9200839912183_1'   ------- old '9200754708482_1'
					ELSE 
						'9200839912183_1'	------- old  '9200754708482_1' 
					END 
				ELSE 
					CASE WHEN OAM.ContractTypeID=1 THEN --W2
						'9200839912183_1'  ------- old   '9200754708482_1'
					ELSE
						'9200839912183_1'  -- 9200789205467_1----- old   '9200754708482_1' 
					END
				END
			,payrollGroupCode=CASE WHEN RM.ClientID=110 THEN 
						'JAW' --inhouse 
				WHEN CAD.StateID=42 then 'PAK' 
				ELSE 
					'AMI' 
				END
			,HoursCode='H'
			,CountryCode='1'
			,OAM.OfferAcceptedID
			,hrs.RequirementHoursPerWeek
			,HireReasonCodeName='New Position'
			,HireReasoncode='new'
		FROM OfferAcceptedMaster OAM WITH(NOLOCK)
		INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
			ON OAT.OfferAcceptedID=OAM.OfferAcceptedID
		INNER JOIN MultipleSelection MS WITH(NOLOCK)
			ON MS.MultipleSelectionID=OAT.MultipleSelectionID
		INNER JOIN Selection S WITH(NOLOCK)
			ON S.SelectionID=MS.SelectionID
		INNER JOIN CandidateMaster CM WITH(NOLOCK) 
			ON CM.CandidateID=S.CandidateID
		LEFT JOIN CandidateContactTxn CCT WITH(NOLOCK)
			ON CCT.CandidateID=CM.CandidateID
		LEFT JOIN Beta_vw_AddressDetail CAD 
			ON CAD.AddressID=CCT.AddressID
		INNER JOIN RequirementMaster RM WITH(NOLOCK)
			ON RM.RequirementID=S.RequirementID
		LEFT JOIN HiringBackgroundAndDrugCheck  HBDC WITH(NOLOCK)							
			ON HBDC.OfferAcceptedID=OAM.OfferAcceptedID
		LEFT JOIN EmploymentOfferAcceptedTXN eoTXN WITH(NOLOCK)
			ON eoTXN.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
		LEFT JOIN Employment EMP WITH(NOLOCK)
			ON EMP.EmploymentOATXNID=eoTXN.EmploymentOATXNID
		LEFT JOIN EmploymentDetail ED WITH(NOLOCK)
			ON ED.EmploymentOATXNID=eoTXN.EmploymentOATXNID
		LEFT JOIN Beta_vw_AddressDetail EDA WITH(NOLOCK)
			ON EDA.AddressID=ED.AddressID
		LEFT JOIN RequirementLocation RL WITH(NOLOCK)
			ON RM.RequirementID=RL.RequirementID
		LEFT JOIN Beta_vw_AddressDetail REQADD WITH(NOLOCK)
			ON REQADD.AddressID=RL.AddressID
		LEFT JOIN (SELECT RequirementHoursPerWeek=MAX(RequirementHoursPerWeek),RequirementID
			FROM  RequirementShiftTimings rs WITH(NOLOCK)
			Group By RS.RequirementID) hrs ON hrs.RequirementID=RM.RequirementID
		WHERE OAM.OfferAcceptedID=@OfferAcceptedID

	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

