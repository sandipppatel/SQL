
  
CREATE PROCEDURE [Beta_usp_OfferAccepted_Contract]  
  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 06-12-2015  
-- Parameters : Exec [Beta_usp_OfferAccepted_Contract]  3194,1,6,5  
  
--Updated By : Sweta Rana  
-- Show Letter ConfirmationLetter & Employee Agrr.. When Contract Type = 9 (Permanent)  
  
--SrNo UpdatedDate   UpdateBy		DESC  
--1  03-Nov-2023   Shailesh Desai   Country Ireland Temporary Job Type Contract  
--2  13-Dec-2023   Kruti tur		Added Canada Employment Contract  
--3  09-Jan-2023   Kruti tur		DECLARED @SubContractIDCanada to make subcontractid dynamic  
--4  08-Aug-2024   Shailesh Desai   CAB ID 10732 
-- =============================================  
 @OfferAcceptedID INT =0   
 ,@CompanyID TINYINT=0  
 ,@CountryID INT =0   
 ,@JobTypeID INT =0  
   
AS  
BEGIN  
 BEGIN TRY  
  
 SET NOCOUNT ON;  
   
 DECLARE @ContractTypeID INT  
  
 SELECT @ContractTypeID=OAM.ContractTypeID FROM OfferAcceptedMaster OAM WITH(NOLOCK)  
  WHERE oam.OfferAcceptedID=@OfferAcceptedID AND OAM.CompanyID=@CompanyID  
  
 IF (@CountryID = 3 and @JobTypeID = 9)  
  BEGIN  
   ;WITH subContracts AS  
   (  
    SELECT 1 AS SubContractTypeID,'Letter of Assignment' SubContractName,3 as LetterType UNION          
    SELECT 4 AS SubContractTypeID,'Employment offer letter' SubContractName,1 as LetterType UNION      
    SELECT 8 AS SubContractTypeID,'Employment Contract' SubContractName ,3 as LetterType  
   ) ,  
   ContractType as (  
   SELECT CASE WHEN SubContractTypeID=1 AND (@ContractTypeID IN(1,3,4,5,7)) THEN  
      'Letter of Assignment'       
     WHEN SubContractTypeID=4  AND (@ContractTypeID in(1,3,4,5,7)) THEN  
      'Employment offer letter'       
     WHEN SubContractTypeID=8 AND LetterType=3 AND (@ContractTypeID in(5)) THEN  
      'Employment Contract'  
     END as ContractName  
     ,SubContractTypeID  
     ,@ContractTypeID  as ContractTypeID  
     ,@OfferAcceptedID as OfferAcceptedID  
     ,LetterType  
     ,ContractListBindID=CASE WHEN SubContractTypeID=3 THEN   
       4   
      WHEN SubContractTypeID IN (4) THEN    
       1  
      WHEN SubContractTypeID=5 THEN    
       2  
      WHEN SubContractTypeID IN (1,8)  THEN    
       5  
      ELSE SubContractTypeID END   
     FROM subContracts  
    ), GenerateContract as  
     (SELECT  
     ROW_NUMBER() OVER(PARTITION BY SubContractTypeID ORDER BY OfferAcceptedContractTxnID DESC ) AS RowNumber  
     ,oTxn.OfferAcceptedContractTxnID  
     ,oTxn.OfferAcceptedID  
     ,oTxn.VendorID  
     ,oTxn.ContractTypeID  
     ,oTxn.SubContractTypeID  
     FROM OfferAcceptedContractTXN oTxn WITH(NOLOCK)      
     WHERE oTxn.OfferAcceptedID=@OfferAcceptedID AND CompanyID=@CompanyID  
     )  
  
     SELECT ct.ContractName   
     ,ct.SubContractTypeID as GenerateContractID  
     ,ct.LetterType  
     ,ct.ContractListBindID  
     ,ct.OfferAcceptedID  
     ,ct.ContractTypeID  
     ,GC.OfferAcceptedContractTxnID  
     ,GC.VendorID     
     ,GC.SubContractTypeID  
     FROM ContractType ct  
     LEFT JOIN GenerateContract GC   
      ON GC.SubContractTypeID=ct.SubContractTypeID AND gc.RowNumber=1  
     WHERE ContractName IS NOT NULL  
     ORDER BY OfferAcceptedContractTxnID DESC  
  END  
 ELSE  
  BEGIN  
   IF (@CountryID = 6)  
   BEGIN   
   DECLARE @SubContractIDCanada int = 0  
   SELECT @SubContractIDCanada = keyvalue FROM Appconfig WHERE keytext='CanadaSubContractTypeID'   
   ;WITH subContracts AS  
   (  
    SELECT @SubContractIDCanada AS SubContractTypeID,'Canada Employment Contract' SubContractName ,3 as LetterType  
   ) ,  
   ContractType as (  
   SELECT CASE WHEN SubContractTypeID=@SubContractIDCanada AND LetterType=3  THEN  
      'Canada Employment Contract'  
     END as ContractName  
     ,SubContractTypeID  
     ,@ContractTypeID  as ContractTypeID  
     ,@OfferAcceptedID as OfferAcceptedID  
     ,LetterType  
     ,ContractListBindID=CASE WHEN SubContractTypeID=@SubContractIDCanada THEN   
       1   
      WHEN SubContractTypeID IN (4) THEN    
       1  
      WHEN SubContractTypeID=5 THEN    
       2  
      WHEN SubContractTypeID IN (1,8)  THEN    
       5  
      ELSE SubContractTypeID END   
     FROM subContracts  
    ), GenerateContract as  
     (SELECT  
      ROW_NUMBER() OVER(PARTITION BY SubContractTypeID ORDER BY OfferAcceptedContractTxnID DESC ) AS RowNumber  
      ,oTxn.OfferAcceptedContractTxnID  
      ,oTxn.OfferAcceptedID  
      ,oTxn.VendorID  
      ,oTxn.ContractTypeID  
      ,oTxn.SubContractTypeID  
     FROM OfferAcceptedContractTXN oTxn WITH(NOLOCK)      
     WHERE oTxn.OfferAcceptedID=@OfferAcceptedID AND CompanyID=@CompanyID  
     )  
  
     SELECT ct.ContractName   
     ,ct.SubContractTypeID as GenerateContractID  
     ,ct.LetterType  
     ,ct.ContractListBindID  
     ,ct.OfferAcceptedID  
     ,ct.ContractTypeID  
     ,GC.OfferAcceptedContractTxnID  
     ,GC.VendorID     
     ,GC.SubContractTypeID  
     FROM ContractType ct  
     LEFT JOIN GenerateContract GC   
      ON GC.SubContractTypeID=ct.SubContractTypeID AND gc.RowNumber=1  
     WHERE ContractName IS NOT NULL  
     ORDER BY OfferAcceptedContractTxnID DESC  
   END   
   ELSE IF (@CountryID <> 1)  
   BEGIN  
    ;WITH subContract AS  
    (  
     SELECT 1 AS SubContractTypeID,'Employment Agreement' SubContractName,3 as LetterType UNION  
     SELECT 2 AS SubContractTypeID,'Corp To Corp' SubContractName,3 as LetterType UNION  
     SELECT 3 AS SubContractTypeID,'ExhibitA' SubContractName,3 as LetterType UNION  
     SELECT 4 AS SubContractTypeID,'Confirmation Letter' SubContractName,1 as LetterType UNION  
     SELECT 5 AS SubContractTypeID,'Purchase Order' SubContractName ,2 as LetterType UNION  
     SELECT 7 AS SubContractTypeID,'Permanent Contract' SubContractName ,3 as LetterType  
    ) ,  
    ContractType as (  
    SELECT CASE WHEN SubContractTypeID=1 AND (@ContractTypeID IN(1,3,4,5,7,10)) THEN  
       'Employment Agreement'   
      WHEN SubContractTypeID=2  AND (@ContractTypeID in(2,3,5)) THEN  
       'Corp To Corp'  
      WHEN SubContractTypeID=3  AND (@ContractTypeID in(4,5)) THEN  
       'ExhibitA'  
      WHEN SubContractTypeID=4  AND (@ContractTypeID in(1,3,4,5,7,10)) THEN  
       'Confirmation Letter'  
      WHEN SubContractTypeID=5  AND (@ContractTypeID in(2,3,5)) THEN  
       'Purchase Order'  
      WHEN SubContractTypeID=7 AND LetterType=3 AND (@ContractTypeID in(7)) THEN  
       'Permanent Contract'  
      END as ContractName  
      ,SubContractTypeID  
      ,@ContractTypeID  as ContractTypeID  
      ,@OfferAcceptedID as OfferAcceptedID  
      ,LetterType  
      ,ContractListBindID=CASE WHEN SubContractTypeID=1 and @ContractTypeID=10 THEN   
        10   
       WHEN SubContractTypeID=4 and @ContractTypeID=10 THEN   
        1   
       WHEN SubContractTypeID=3 THEN   
        4   
       WHEN SubContractTypeID=4 THEN    
        1  
       WHEN SubContractTypeID=5 THEN    
        2  
       ELSE SubContractTypeID END   
      FROM subContract  
     ), GenerateContract as  
      (SELECT  
      ROW_NUMBER() OVER(PARTITION BY SubContractTypeID ORDER BY OfferAcceptedContractTxnID DESC ) AS RowNumber  
      ,oTxn.OfferAcceptedContractTxnID  
      ,oTxn.OfferAcceptedID  
      ,oTxn.VendorID  
      ,oTxn.ContractTypeID  
      ,oTxn.SubContractTypeID  
      FROM OfferAcceptedContractTXN oTxn WITH(NOLOCK)      
      WHERE oTxn.OfferAcceptedID=@OfferAcceptedID AND CompanyID=@CompanyID  
      )  
  
      SELECT ct.ContractName   
      ,ct.SubContractTypeID as GenerateContractID  
      ,ct.LetterType  
      ,ct.ContractListBindID  
      ,ct.OfferAcceptedID  
      ,ct.ContractTypeID  
      ,GC.OfferAcceptedContractTxnID  
      ,GC.VendorID     
      ,GC.SubContractTypeID  
      FROM ContractType ct  
      LEFT JOIN GenerateContract GC   
       ON GC.SubContractTypeID=ct.SubContractTypeID AND gc.RowNumber=1  
      WHERE ContractName IS NOT NULL  
      ORDER BY OfferAcceptedContractTxnID DESC  
     
   END  
   ELSE   
  
   BEGIN   
   ;WITH subContract AS  
 (  
  SELECT 1 AS SubContractTypeID,'Employment Agreement' SubContractName,3 as LetterType UNION  
  SELECT 2 AS SubContractTypeID,'Corp To Corp' SubContractName,3 as LetterType UNION  
  SELECT 3 AS SubContractTypeID,'ExhibitA' SubContractName,3 as LetterType UNION  
  SELECT 4 AS SubContractTypeID,'Confirmation Letter' SubContractName,1 as LetterType UNION  
  SELECT 5 AS SubContractTypeID,'Purchase Order' SubContractName ,2 as LetterType UNION  
  SELECT 7 AS SubContractTypeID,'Permanent Contract' SubContractName ,3 as LetterType  
 ) ,  
 ContractType as (  
 SELECT CASE WHEN SubContractTypeID=1 AND (@ContractTypeID IN(1,3,4,5,7)) THEN  
    'Employment Agreement'   
   WHEN SubContractTypeID=2  AND (@ContractTypeID in(2,3,5)) THEN  
    'Corp To Corp'  
   WHEN SubContractTypeID=3  AND (@ContractTypeID in(4,5)) THEN  
    'ExhibitA'  
   WHEN SubContractTypeID=4  AND (@ContractTypeID in(1,3,4,5,7)) THEN  
    'Confirmation Letter'  
   WHEN SubContractTypeID=5  AND (@ContractTypeID in(2,3,5)) THEN  
    'Purchase Order'  
   WHEN SubContractTypeID=7 AND LetterType=3 AND (@ContractTypeID in(7)) THEN  
    'Permanent Contract'  
   END as ContractName  
   ,SubContractTypeID  
   ,@ContractTypeID  as ContractTypeID  
   ,@OfferAcceptedID as OfferAcceptedID  
   ,LetterType  
   ,ContractListBindID=CASE WHEN SubContractTypeID=3 THEN   
     4   
    WHEN SubContractTypeID=4 THEN    
     1  
    WHEN SubContractTypeID=5 THEN    
     2  
    ELSE SubContractTypeID END   
   FROM subContract  
  ), GenerateContract as  
   (SELECT  
   ROW_NUMBER() OVER(PARTITION BY SubContractTypeID ORDER BY OfferAcceptedContractTxnID DESC ) AS RowNumber  
   ,oTxn.OfferAcceptedContractTxnID  
   ,oTxn.OfferAcceptedID  
   ,oTxn.VendorID  
   ,oTxn.ContractTypeID  
   ,oTxn.SubContractTypeID  
   FROM OfferAcceptedContractTXN oTxn WITH(NOLOCK)      
   WHERE oTxn.OfferAcceptedID=@OfferAcceptedID AND CompanyID=@CompanyID  
   )  
  
   SELECT ct.ContractName   
   ,ct.SubContractTypeID as GenerateContractID  
   ,ct.LetterType  
   ,ct.ContractListBindID  
   ,ct.OfferAcceptedID  
   ,ct.ContractTypeID  
   ,GC.OfferAcceptedContractTxnID  
   ,GC.VendorID     
   ,GC.SubContractTypeID  
   FROM ContractType ct  
   LEFT JOIN GenerateContract GC   
    ON GC.SubContractTypeID=ct.SubContractTypeID AND gc.RowNumber=1  
   WHERE ContractName IS NOT NULL  
   ORDER BY OfferAcceptedContractTxnID DESC  
   END   
  
     
  END  
   
 END TRY         
    BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
 END CATCH;  
END

GO

