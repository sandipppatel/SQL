CREATE PROCEDURE [Usp_Service_InsuranceEligibility_OtherThanCurrent]
/*
	Author		:	Nehal T
	Update date	:	4th April 2017
	Description	:	Service runs everyday 11:00 AM EST...................
				     1st NOV - Exclude Talon and Viaquest candidate from the notification
 	Parameters	:	Exec [Usp_Service_InsuranceEligibility_OtherThanCurrent]
*/
AS
BEGIN
	BEGIN TRY
--	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		-- The # of rows affected ny the different commands
		-- does not interest the application, so turn NOCOUNT ON
		SET NOCOUNT ON

	--DECLARE @LastWeekMonday DATETIME=DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0))
	--DECLARE @LastWeekSunday DATETIME=DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0))
	
	SELECT  ROW_NUMBER() OVER (
			ORDER BY Ss.SelectionID ASC
		) AS 'Rownum'	
		,CandidateName=ISNULL(nullif(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),''),cm.Email)
		,CLI.ClientName
		,RM.RequirementCode
		,EmploymentStartDate=CONVERT(VARCHAR(15),E.EmploymentStartDate,101)
		,EmploymentEndDate=CONVERT(VARCHAR(15),enddate.EmploymentExpectedEndDate,101)
		,HIM.HealthInsuranceName		
		,CAST (EHI.IsInsured AS INT) as IsInsuredHI	
		,InsuranceStartDate = CONVERT(VARCHAR(15),EHI.StartDate,101)
		,InsuranceEndDate = CONVERT(VARCHAR(15),EHI.EndDate,101)		
		,HICT.TypeOfCoverage
		,EHIM.MembershipID
		,EHIC.Comments
	FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
		INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
			ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
		INNER JOIN MultipleSelection MS WITH(NOLOCK) 
			ON MS.MultipleSelectionID=oTxn.MultipleSelectionID
				AND MS.ActionTaken=7
		INNER JOIN Selection SS WITH(NOLOCK)
			ON SS.SelectionID=MS.SelectionID

		INNER JOIN CandidateMaster CM WITH(NOLOCK)
			ON CM.CandidateID=SS.CandidateID
	     left join CandidatePortal CP WITH(NOLOCK) 
			 ON CP.CandidateID = CM.CandidateID
		INNER JOIN RequirementMaster RM WITH(NOLOCK)
			ON RM.RequirementID=SS.RequirementID
		INNER JOIN ClientMaster CLI WITH(NOLOCK)
			ON CLI.ClientID=RM.ClientID

		INNER JOIN Employment E WITH(NOLOCK)
			ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID
		-------------Employment Health Insurance JOIN-------------------
			LEFT JOIN EmploymentHealthInsurance EHI WITH (NOLOCK)
			ON E.EmploymentOATXNID = EHI.EmploymentOATXNID

			INNER JOIN HealthInsuranceMaster HIM WITH (NOLOCK) 
			ON HIM.HealthInsuranceID = EHI.HealthInsuranceID

			INNER JOIN HealthInsuranceCoverageType HICT WITH (NOLOCK)
			ON HICT.HealthInsuranceCoverageTypeID = EHI.HealthInsuranceCoverageTypeID

			LEFT JOIN EmploymentHealthInsuranceMembership EHIM WITH(NOLOCK)
			ON EHIM.EmploymentHealthInsuranceID = EHI.EmploymentHealthInsuranceID

			LEFT JOIN EmploymentHealthInsuranceComment EHIC WITH(NOLOCK)
			ON EHIC.EmploymentHealthInsuranceID = EHI.EmploymentHealthInsuranceID
		------------------------------------------------------------------
		INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
			ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
		LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
						RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
						FROM EmploymentEnd
					) enddate ON enddate.EmploymentOATXNID = eoTxn.EmploymentOATXNID AND destrank=1					
	WHERE EPSD.EmploymentProjectStatusMasterID<>1
			AND DATEDIFF(Day, enddate.EmploymentExpectedEndDate, GetDate())=1
			AND CLI.ClientAccountTypeID = 1 ------  ONLY FOR RCI CA
			--AND CP.PortalNameID NOT IN (11,12,17) ------  NOT FOR VETERANCE CANDIDATE ( 11 = RCI Veteran, 12 = SourceVets (ViaQuest), 17 = ViaQuest(Payroll))
		--AND E.ModifiedDate >=@LastWeekMonday
		--AND E.ModifiedDate<=@LastWeekSunday

	--SELECT LastWeekFriday =convert(varchar(15), @LastWeekMonday,101)
	--	 , LastWeekSunday =convert(varchar(15),@LastWeekSunday,101)
			
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

