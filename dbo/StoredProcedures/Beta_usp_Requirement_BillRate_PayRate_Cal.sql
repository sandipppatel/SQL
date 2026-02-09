CREATE PROCEDURE [Beta_usp_Requirement_BillRate_PayRate_Cal]   
--=========================================  
 --Author  : Sweta Rana  
 --Created date : 9-1-2019  
 --Description : Calculation for Bill Rate and Pay Rate calculation  
 --EXEC Beta_usp_Requirement_BillRate_PayRate_Cal NULL,1,NULL,100,1,'1,2'  
  
--   SELECT * FROM [dbo].[MarkupRateForClient]( NULL,1,NULL,100,1,'1,2')  
  
 
--===============================================  
--Update History :-  
------------------------------------------------------------------------------------------------------  
--SrNo.                        UpdatedDate                    UpdatedBy                     Description  
--1                            13-Sept-2023       Kruti tur                     Edited bill rate size - 9910
--2                            31-Dec-2025        Sandip Patel                  Replace Column name instead of *   
-----------------------------------------------------------------------------------------------------  
 @JobTitleID INT=NULL  
,@ClientID INT=NULL  
,@CategoryID INT =NULL  
,@BillRate DECIMAL(9,2)=NULL  
,@CompanyID TINYINT=NULL  
,@ContractTypeID Varchar(50)=NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON  
  
  IF OBJECT_ID('tempdb..#Markupdata') IS NOT NULL  
    BEGIN  
     DROP TABLE #Markupdata  
    END   
  
  CREATE TABLE #Markupdata   
  (PayRate       DECIMAL(9,2),  
   ActualBillRate DECIMAL(9,2),  
   MarkupRate DECIMAL(9,2),  
   Margin  DECIMAL(9,2),  
   MinPayRate DECIMAL(9,2),  
   MaxPayRate DECIMAL(9,2)  
    )  
    
    
     
  
  
  INSERT INTO #Markupdata(PayRate, ActualBillRate, MarkupRate, Margin, MinPayRate,  MaxPayRate)
  SELECT PayRate,	ActualBillRate,	MarkupRate,	Margin,	MinPayRate,	MaxPayRate FROM   
  [dbo].[MarkupRateForClient]( @JobTitleID,@ClientID,@CategoryID,@BillRate,@CompanyID,@ContractTypeID)  
  
  SELECT PayRate, ActualBillRate, MarkupRate, Margin, MinPayRate,  MaxPayRate from #Markupdata  
  
  SET NOCOUNT OFF  
 END TRY  
 BEGIN CATCH  
  EXEC dbo.uspErrorHandling  
 END CATCH;  
END

GO

