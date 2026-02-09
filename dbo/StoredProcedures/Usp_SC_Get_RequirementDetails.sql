
CREATE PROCEDURE [Usp_SC_Get_RequirementDetails]
	
/*
Author		:	Haresh
Created ON.	:	10-Dec-2015
Description :	Get Requirement Display Details
				Task 1467 --nikita
Parameter	:	exec Usp_SC_Get_RequirementDetails @RequirementID = 3648
------------------------------------------------------------------------------------------------
History:
Author			Date			Description
------------------------------------------------------------------------------------------------
Suchit			08-06-2022		Unused joined removed, Unused select statement removed
------------------------------------------------------------------------------------------------
===========================================================================
--Restructure by :  Nevish Jariwala
--Restructure by :  19/Jan/2023
--Purposed : Show salary only on location which have california low
=========================================================================
*/

@RequirementID INT = NULL,
@CandidateID   INT = 0
AS
BEGIN
	BEGIN TRY
	    SET NOCOUNT ON;
	    
		 SELECT 
		 	rm.RequirementID,
		    rm.RequirementCode,
			rm.RequirementJobDescription,
            rm.ActualRequirement,
            rm.IsClientUpdated,
            rm.IsRequirementOpenDateASAP,
            rm.SubjectLine,
		 	CASE
		         WHEN RM.JobTypeID = 5
		         THEN 'Permanent'
		         ELSE ISNULL(RM.RequirementDuration, '0')
		     END AS RequirementDuration,
		 	jtm.JobTitleText,
			zm.ZIPCode,
		 	COALESCE(ctm.CityName+', ', '')+COALESCE(stm.StateShortName+' ', '')+ISNULL(zm.ZIPCode, '') AS RequirementAddress,
		 	RequirementOpenDate = CASE
		                               WHEN rm.RequirementOpenDate IS NULL
		                               THEN ''
		                               ELSE CONVERT(VARCHAR(12), rm.RequirementOpenDate, 101)
		                           END,
		 	 CreatedDate = CASE
		                        WHEN Rdate.CreatedDate IS NULL
		                        THEN ''
		                        ELSE CONVERT(VARCHAR(12), Rdate.CreatedDate, 101)
		                    END,
		 	CAST(ISNULL(RPT.IsSearchPriority, 0) AS BIT) AS IsPriority,
		 	rst.RequirementShiftTimingFrom,
		     rst.RequirementShiftTimingTo,
		     rst.RequirementSecondShiftTimingFrom,
		     rst.RequirementSecondShiftTimingTo,
		     rst.RequirementThirdShiftTimingFrom,
		     rst.RequirementThirdShiftTimingTo,
		     rst.RequirementHoursPerWeek,
			(CASE WHEN ISNULL(rate.MinPayRate,0) > 0 THEN rate.MinPayRate ELSE CAST((ISNULL(rate.BillRateFromClient,0) - ISNULL(rate.BillRateFromClient,0)*6/100)/1.4 AS DECIMAL(9,2)) END) AS MinPayRate,
			(CASE WHEN ISNULL(rate.MaxPayRate,0) > 0 THEN rate.MaxPayRate ELSE CAST(ISNULL(rate.BillRateFromClient,0)/1.4 AS DECIMAL(9,2)) END) AS MaxPayRate,
			PayRateTypeText = (select top 1 displaypayratetypetext from payratetypemaster with (nolock) where PayRateTypeID=rate.payratetypeid) ,
			(SELECT ISNULL((SELECT TOP 1 cum.Code FROM CurrencyMaster cum
				WHERE cum.CurrencyID = rate.PayRateToCandidateCurrencyID)
			, 'USD')) AS PayRateToCandidateCurrencyCode
			,(SELECT ISNULL(LST.IsSalaryVisible, 0) FROM LocationSalaryTxn LST WITH(NOLOCK) WHERE LST.CountryID = rl.CountryID
						AND LST.StateID = rl.StateID AND ((LST.CityID = 0 AND 1=1) OR (LST.CityID > 0 AND LST.CityID = rl.CityID))
					) AS IsSalaryVisible
		 FROM RequirementMaster rm WITH (NOLOCK)
		     INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON jtm.JobTitleID = rm.JobTitleID
		     INNER JOIN ClientMaster cm WITH (NOLOCK) ON cm.ClientID = rm.ClientID
		     LEFT JOIN vw_RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID
		     LEFT JOIN AddressMaster am WITH (NOLOCK) ON rl.AddressID = am.AddressID
		     LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) ON zm.ZIPCodeID = am.ZIPCodeID
		     LEFT JOIN CityMaster ctm WITH (NOLOCK) ON ctm.CityID = zm.CityID
		     LEFT JOIN StateMaster stm WITH (NOLOCK) ON stm.StateID = ctm.StateID
		     LEFT JOIN CountryMaster cttm WITH (NOLOCK) ON stm.CountryID = cttm.CountryID
		     LEFT JOIN RequirementShiftTimings rst WITH (NOLOCK) ON rst.RequirementID = rm.RequirementID
		     LEFT JOIN RequirementStatusTxn rstxn WITH (NOLOCK) ON rstxn.RequirementID = rm.RequirementID
		     LEFT JOIN RequirementUpdateClient ruc WITH (NOLOCK) ON ruc.RequirementID = rm.RequirementID
		     LEFT JOIN RequirementVMSManager vms WITH (NOLOCK) ON vms.RequirementID = rm.RequirementID
		     LEFT JOIN RequirementDates Rdate WITH (NOLOCK) ON Rdate.RequirementID = rm.RequirementID 
			 LEFT JOIN RequirementRate rate WITH (NOLOCK) ON rate.RequirementID = rm.RequirementID
		 	LEFT OUTER JOIN RequirementPriorityTxn RPT WITH (NOLOCK) ON RM.RequirementID = RPT.RequirementID
		 WHERE rm.RequirementID = @RequirementID; 
	
	    EXEC Usp_Requirement_GetOtherLocation
	         @RequirementID;
	    IF(@CandidateID <> 0)
	        BEGIN
	            EXEC [usp_RTN_CandidateStatusOnAppliedJob]
	                 @RequirementID,
	                 @CandidateID;                     
	        END;
	    EXEC [Usp_Get_RequirementFeedbackStatusMasterByID]
	         @RequirementID; 
	    RETURN @RequirementID; 
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling;
	END CATCH;
END;

GO

