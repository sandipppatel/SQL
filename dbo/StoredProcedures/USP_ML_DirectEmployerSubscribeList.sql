CREATE PROCEDURE [dbo].[USP_ML_DirectEmployerSubscribeList] 
-- ============================================= 
-- Author:		Sandip Patel. 
-- Create date: 17-12-2021 
-- Description: Client JobCollection detail  
-- Parameters	:	

--History:   Updated by     Date           Change
 --SR.No
--    1      Sunil Jadhav      13/05/2025             Change the logic according to the company and SourceID ()
-- ============================================= 
AS 
BEGIN 
	 SET NOCOUNT ON; 
         BEGIN TRY 
 
			;WITH CLient as ( 
			 SELECT DISTINCT SS.JobScrapingCompanyID AS SAClientID, 
							Company = CASE WHEN SS.SourceID IN (1, 2) THEN JSC.Company  
									WHEN SS.SourceID =2 THEN (SELECT ClientName FROM TalentArbor.Dbo.ClientMaster WITH(NOLOCK)  
										where CompanyID IN (1,14) AND IsActive = 1 AND ClientID = SS.JobScrapingCompanyID) ELSE JSC.Company END 
						 FROM SubscribeScore SS WITH (NOLOCK) --LEFT JOIN ClientMaptoScrapingCompany CLMap WITH (NOLOCK) ON CLMap.ClientID = SS.ClientID 
							  LEFT JOIN JobScrapingCompany JSC WITH (NOLOCK) ON JSC.JobScrapingCompanyID = SS.JobScrapingCompanyID 
						 WHERE SS.IsActive = 1 
							   AND SS.IsSubscribed = 1 
							   AND SS.SourceID IN (1,2)
 
			) 
			Select * from Client   
 
	--		--SELECT ROW_NUMBER() OVER(ORDER BY JC.JobCollectionID) Srn, 
	--		--							JC.JobCollectionID,JobTitle,Location, ZipCode, JobDescription 
	--		Select Count(1) 
	--								FROM JobCollection JC WITH (NOLOCK) 
	--								  INNER JOIN JobCollectionScore SC WITH (NOLOCK) ON SC.JobCollectionID = JC.JobCollectionID 
	--								  INNER JOIN CLient C WITH(NOLOCK) On C.Company = JC.Client 
	--								  Where GETDATE() <= ExpirationDate 
	END TRY 
	BEGIN CATCH 
		EXEC uspErrorHandling; 
	END CATCH 
END

GO

