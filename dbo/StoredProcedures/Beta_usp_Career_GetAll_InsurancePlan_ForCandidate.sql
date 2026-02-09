CREATE PROCEDURE [Beta_usp_Career_GetAll_InsurancePlan_ForCandidate]
	-- =============================================
-- Author		: Sweta Rana
-- Create date	: 11-10-2021
-- Description	: Get All Record of dbo.InsurancePlan By ConsultantType and EmploymentType
--Parameters	: Exec [Beta_usp_Career_GetAll_InsurancePlan_ForCandidate] 1429625,19749019,2022
-- =============================================
	
	@CandidateID INT=0,
	@SelectionID INT=0,
	@Year INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ConsultantType INT=0,@EmploymentType INT=0;
		Declare @EmploymentStartDate DATETIME 
		DECLARE @URL VARCHAR(100) = NULL
		SELECT @URL = URLName FROM WebSiteUrl WHERE URLID = 9

		SET @ConsultantType=(SELECT CASE WHEN RM.ClientID=110 THEN 1 ELSE  2 END
								FROM SELECTION S WITH(NOLOCK)
								LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON S.RequirementID=RM.RequirementID
								Where CandidateID=@CandidateID and S.SelectionID=@SelectionID)

		SELECT @EmploymentType= CASE WHEN EmploymentType=0 THEN 1 ELSE ISNULL(EMP.EmploymentType,1) END ,
		@EmploymentStartDate=ISNULL(EMP.EmploymentStartDate,OAM.OfferAcceptedStartDate) 
		FROM Selection S WITH(NOLOCK)
						INNER JOIN MultipleSelection MS WITH(NOLOCK)
							ON MS.SelectionID=S.SelectionID AND MS.ActionTaken=7
						INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK)
							ON oTxn.MultipleSelectionID=MS.MultipleSelectionID
						INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK)
							ON OAM.OfferAcceptedID=oTxn.OfferAcceptedID						
						LEFT JOIN EmploymentOfferAcceptedTXN eoTXN WITH(NOLOCK)
							ON eoTXN.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
						LEFT JOIN Employment EMP WITH(NOLOCK)
							ON EMP.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						LEFT JOIN EmploymentDetail ED WITH(NOLOCK)
							ON ED.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						Where S.SelectionID=@SelectionID And S.CandidateID=@CandidateID



		--Added By Sweta - 2021-12-09
		DECLARE @StartdateForNextYearEnrollement varchar(15),@EndDateForNextYearEnrollment varchar(15)
		DECLARE @StartdateForCurrYearEnrollement varchar(20),@EndDateForCurrYearEnrollment varchar(20)
		DECLARE @CurrYear INT,@DaysDiff INT,@Nextyear INT

		SET @CurrYear =  CAST(DATEPART(YEAR,GETDATE()) as INT)
		SET @Nextyear = CAST(DATEPART(YEAR,GETDATE()) as INT) +  1
		IF(@ConsultantType=1 AND @EmploymentType=2)
			BEGIN
				SET @StartdateForNextYearEnrollement = CAST(@Nextyear as varchar) +'/' +'10'+'/'+'08' 
				SET @EndDateForNextYearEnrollment = CAST(@Nextyear as varchar) +'/' +'12'+'/'+'08' 
			END
		ELSE
			BEGIN
				SET @StartdateForNextYearEnrollement = CAST(@Nextyear as varchar) +'/' +'10'+'/'+'25'
				SET @EndDateForNextYearEnrollment = CAST(@Nextyear as varchar) +'/' +'12'+'/'+'08'
			END

			SET @StartdateForCurrYearEnrollement = CAST( @CurrYear as varchar) +'/'+ '01'+'/'+'01' 
			SET @EndDateForCurrYearEnrollment = CAST( @CurrYear as varchar) +'/' +'12'+'/'+'08'
			SET @DaysDiff = DATEDIFF(Day,CONVERT(VARCHAR(12),@EmploymentStartDate,101),CONVERT(VARCHAR(12),GETDATE(),101))


		DECLARE @IsNextYearButtonShow BIT=0
		SELECT @IsNextYearButtonShow=CASE WHEN (((CAST(GETDATE() AS DATE))>= CAST(@StartdateForNextYearEnrollement as Date)) AND ((CAST(GETDATE() AS DATE)) <= CAST(@EndDateForNextYearEnrollment As date))) OR (@DaysDiff >=90) THEN 1
			ELSE 
				0 
			END

		SELECT DISTINCT IP.InsuranceTypeID
		,ITM.InsuranceName
		,HIM.HealthInsuranceID
		,HIM.HealthInsuranceName		
		,IP.Year
		,IP.Description
		,PriceOne = (Select Top 1 Price From InsurancePlan IPP WITH(NOLOCK) WHERE IPP.HealthInsuranceID = HIM.HealthInsuranceID AND IPP.Year = @Year AND IPP.HealthInsuranceCoverageTypeID = 1
		AND ConsultantType=@ConsultantType
				AND EmploymentType=@EmploymentType
		)
		,PriceTwo = (Select Top 1  Price From InsurancePlan IPP WITH(NOLOCK) WHERE IPP.HealthInsuranceID = HIM.HealthInsuranceID AND IPP.Year = @Year AND IPP.HealthInsuranceCoverageTypeID = 2
			AND ConsultantType=@ConsultantType
			AND EmploymentType=@EmploymentType)
		,PriceThree = (Select Top 1  Price From InsurancePlan IPP WITH(NOLOCK) WHERE IPP.HealthInsuranceID = HIM.HealthInsuranceID AND IPP.Year = @Year AND IPP.HealthInsuranceCoverageTypeID = 3
			AND ConsultantType=@ConsultantType
			AND EmploymentType=@EmploymentType)
		,PriceFour = (Select Top 1  Price From InsurancePlan IPP WITH(NOLOCK) WHERE IPP.HealthInsuranceID = HIM.HealthInsuranceID AND IPP.Year = @Year AND IPP.HealthInsuranceCoverageTypeID = 4
			AND ConsultantType=@ConsultantType
			AND EmploymentType=@EmploymentType)
		,IP.ConsultantType
		,Ip.EmploymentType
		,ISNULL(@URL+ CASE WHEN IP.ConsultantType=1 THEN 'Internal' ELSE 'External' END +'/'+ LTRIM(RTRIM(STR(IP.[YEAR])))
			+'/'+CASE WHEN IP.EmploymentType=1 THEN 'Contract' ELSE 'Permanent' END +'/'+ CR.FileName
			,'#!')as FileLink		
		,CR.FileName
		,CONVERT(VARCHAR(12),@EmploymentStartDate,101)as EmploymentStartDate
		--,IsDisplayNextYearButton= (SELECT CASE WHEN (((CAST(GETDATE() AS DATE))>= CAST(@StartdateForNextYearEnrollement as Date)) AND ((CAST(GETDATE() AS DATE)) <= CAST(@EndDateForNextYearEnrollment As date))) OR (@DaysDiff >=90) THEN 1 ELSE 0 END)
		,IsDisplayNextYearButton=CASE WHEN EXISTS(
			select 1 from CandidatePlanTxn SS WITH(NOLOCK) WHERE SS.selectionID=@SelectionID AND Year=@Nextyear)
		 THEN 
			1 
		 ELSE 
			@IsNextYearButtonShow 
		 END
		,IsDisplayCurrentYearButton= (SELECT CASE WHEN CAST(GETDATE() AS DATE) >=@StartdateForCurrYearEnrollement AND CAST(GETDATE() AS DATE) <= @EndDateForCurrYearEnrollment THEN 1 ELSE 0 END)
		

		--,Ip.InsurancePlanID
		FROM InsurancePlan IP WITH(NOLOCK) 
		INNER JOIN InsuranceTypeMaster ITM  WITH(NOLOCK) ON ITM.InsuranceTypeID = IP.InsuranceTypeID
		INNER JOIN HealthInsuranceMaster HIM  WITH(NOLOCK) ON HIM.HealthInsuranceID = IP.HealthInsuranceID
		LEFT JOIN InsurancePlanFileTxn IFT WITH (NOLOCK) ON IFT.HealthInsuranceID=IP.HealthInsuranceID AND IFT.Year=IP.Year --and IFT.Year = @year 
		LEFT JOIN ConsultantResource CR WITH(NOLOCK) ON  IFT.ConsultantResourceID=CR.ConsultantResourceID
		WHERE IP.Year = @Year
		AND IP.ConsultantType=@ConsultantType
		AND IP.EmploymentType=@EmploymentType

		--AND CR.ConsultantType=@ConsultantType
		--AND CR.Employmenttype=@EmploymentType
		
		GROUP BY IP.InsuranceTypeID,ITM.InsuranceName,HIM.HealthInsuranceID,HIM.HealthInsuranceName,IP.Year,IP.Description,IP.ConsultantType
		,Ip.EmploymentType,CR.FileName
		

		Order by IP.InsuranceTypeID ASC
				
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

