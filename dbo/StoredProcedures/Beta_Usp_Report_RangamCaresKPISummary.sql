CREATE PROCEDURE [Beta_Usp_Report_RangamCaresKPISummary] 

/*-----------------------------------------------------------
Author		: Sweta Rana
Creadted On	: 6-12-2019
Description	: Generate Rangam Cares KPI Summary for report.
Parameters	: 
Exec [dbo].[Beta_Usp_Report_RangamCaresKPISummary] 244, 
			  @StartDate   = '2019-09-01',
			  @EndDate   = '2019-09-30',
			 @Kpitype= 1,
			@CompanyID= 1,
			@ReportTypeID=25


-- Days To Clear 
-- Get All the Days to Clear for each of the User Date wise 
-- For Ashita , its AVg of all the executive under her


-- Audit Pass
-- THis is to be calcultaed for Aashita and PrakashChavda
-- Get all the OfferAccepted of executive under Aashita , check if Final Audit pass id done
-- If Yes  get number of days required for Process 
-- Average of each is Audit pass KPI for Aashita


-- CandidateSatisfaction
-- Get From OnBoarding Survey
-- Q2.  Question ID 10 IN SurveyQuestion
--IF OfferedAswer is 23 - 100%
--IF OfferedAswer is 23 - 95%
-- ELSE 0
-- Q3.  Question ID 11 IN SurveyQuestion
--IF OfferedAswer is 27 - 100%
--IF OfferedAswer is 28 - 95%
-- ELSE 0
-- Get All the CandidateSatisfaction for each of the User Date wise 
-- For Ashita , its AVg of all the executive under her

--Escalation 
-- Get Total Escalation
-- Onboarding Team Escalation must be 5 % , IF it is more than 5% it Hit the KPI of Aashita as 2 % of 10% 
-- For each Member is Divide 7 % as ClientWise and if Abott has 2 Escaltion which is handled by sanju then it must effect sanju's KPI


---------------------------------------------------------------
*/

--DECLARE 
@UserID    INT      = 0,
@StartDate DATETIME = NULL, ---'2019-01-01 00:00:00.000', --'2018-01-01'	   
@EndDate   DATETIME = NULL, ---'2019-12-31 00:00:00.000',--'2018-01-31'
@Kpitype   INT      = 0,
@CompanyID TINYINT  = 1,
@ReportTypeID INT = 1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
		   IF(@ReportTypeID=(select KeyValue from AppConfig WITH (NOLOCK)Where KeyText Like 'OnBoarding.ReportType'))
			BEGIN
				EXEC Beta_Usp_Report_OnBoardingKPISummary  @UserID , @StartDate ,@EndDate ,@Kpitype ,@CompanyID ,@ReportTypeID
			END
		 ELSE IF(@ReportTypeID=(select KeyValue from AppConfig WITH (NOLOCK)Where KeyText Like 'OffBoard.ReportType'))
		 BEGIN
			 EXEC Beta_Usp_Report_OffBoardingKPISummary @UserID , @StartDate ,@EndDate ,@Kpitype ,@CompanyID ,@ReportTypeID
		 END
		 ELSE  IF(@ReportTypeID=(select KeyValue from AppConfig WITH (NOLOCK)Where KeyText Like 'Compliance.ReportType'))
			 BEGIN
				EXEC Beta_Usp_Report_ComplianceKPISummary @UserID , @StartDate ,@EndDate ,@Kpitype ,@CompanyID ,@ReportTypeID
			 END


             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

