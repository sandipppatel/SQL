CREATE PROCEDURE [Beta_Usp_Career_GetAll_CityStateorZipCode]  
-- =============================================  
-- Author  : Drashti Patel  
-- Create date : 15th March 2019  
-- Description : Get All Record of dbo.CityMaster or StateMaster or ZIPCodeMaster  
--Parameters : Exec [Beta_Usp_Career_GetAll_CityStateorZipCode] 'ci'  
-- =============================================  
--Update History
--Srno.		Updated By		Updated On			Description
--1.		Brijesh			03-Dec-2024			Handled null @search param  
@search VARCHAR(100) = NULL,  
@CountryID INT = 1  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
  
    --DECLARE @CountryCompanyID INT = 1  
  
    --IF(@CountryID <> 0)  
    --BEGIN  
    --SET @CountryCompanyID = (SELECT CompanyId FROM CountryMaster WITH(NOLOCK) WHERE CountryID = @CountryID)  
    --END  
   IF(@search IS NOT NULL and @search <> '')
			 BEGIN
             SELECT CONCAT('c-', CAST(CM.CityID AS VARCHAR(20))) AS ID,  
                    CONCAT(cm.CityName, ' (', CM.CityName, ',', sm.StateShortName, ')') AS Name --New jer new jer, NJ  
             FROM CityMaster CM WITH (NOLOCK)  
                  INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CM.StateID  
             WHERE CM.CityName LIKE @search+'%' AND SM.CountryID = @CountryID --CM.CompanyID = @CountryCompanyID  
             UNION ALL  
             SELECT CONCAT('s-', CAST(StateID AS VARCHAR(20))) AS ID,  
                    CONCAT(StateName, ' ', '(', StateShortName, ')') AS Name  
             FROM StateMaster WITH (NOLOCK)  
             --INNER JOIN CountryMaster CTM WITH (NOLOCK) ON SM.CountryID = CTM.CountryID  
             WHERE StateName LIKE @search+'%' AND CountryID = @CountryID --CompanyID = @CountryCompanyID  
             UNION ALL  
             SELECT CONCAT('z-', CAST(ZCM.ZIPCode AS VARCHAR(20))) AS ID, --Chnage by Nevish, ZipCodeID to ZIPCode  
                    CONCAT(ZCM.ZIPCode, ' (', CM.CityName, ','+SM.StateShortName, ',', ZCM.ZIPCode, ')') AS Name --08873 NewJer,NJ,08873  
             FROM ZIPCodeMaster ZCM WITH (NOLOCK)  
                  INNER JOIN CityMaster CM WITH (NOLOCK) ON CM.CityID = ZCM.CityID  
                  INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CM.StateID  
             WHERE ZCM.ZIPCode LIKE @search+'%' AND SM.CountryID = @CountryID --  ZCM.CompanyID = @CountryCompanyID;  
       
	   END
		 ELSE
		 BEGIN
			 SELECT top 10 CONCAT('c-', CAST(CM.CityID AS VARCHAR(20))) AS ID,
                    CONCAT(cm.CityName, ' (', CM.CityName, ',', sm.StateShortName, ')') AS Name --New jer new jer, NJ
             FROM CityMaster CM WITH (NOLOCK)
                  INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CM.StateID
             WHERE SM.CountryID = @CountryID --CM.CompanyID = @CountryCompanyID
             UNION ALL
             SELECT top 10 CONCAT('s-', CAST(StateID AS VARCHAR(20))) AS ID,
                    CONCAT(StateName, ' ', '(', StateShortName, ')') AS Name
             FROM StateMaster WITH (NOLOCK)
             --INNER JOIN CountryMaster CTM WITH (NOLOCK) ON SM.CountryID = CTM.CountryID
             WHERE CountryID = @CountryID --CompanyID = @CountryCompanyID
             UNION ALL
             SELECT top 10 CONCAT('z-', CAST(ZCM.ZIPCode AS VARCHAR(20))) AS ID, --Chnage by Nevish, ZipCodeID to ZIPCode
                    CONCAT(ZCM.ZIPCode, ' (', CM.CityName, ','+SM.StateShortName, ',', ZCM.ZIPCode, ')') AS Name --08873 NewJer,NJ,08873
             FROM ZIPCodeMaster ZCM WITH (NOLOCK)
                  INNER JOIN CityMaster CM WITH (NOLOCK) ON CM.CityID = ZCM.CityID
                  INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CM.StateID
             WHERE SM.CountryID = @CountryID --  ZCM.CompanyID = @CountryCompanyID;
		 END
	   END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

