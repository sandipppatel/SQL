

  
CREATE PROCEDURE[Usp_SC_JobSeeker_Get_BasicInformation]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 15 SEPT 2022  
-- Description : Get Candidate Details  
-- EXEC Usp_SC_JobSeeker_Get_BasicInformation 9346  
/* History  
Author  Date  Description  
Suchit  23-11-22 CreatedDate added  
Suchit  08-12-22 ModifiedDate added  
*/  
-- =============================================  
@CandidateID INT=0  
AS  
BEGIN  
 SET NOCOUNT ON;      
    BEGIN TRY    
    
  SELECT CM.CandidateID  
   ,CM.Prefix  
   ,CM.FirstName  
   ,CM.MiddleName  
   ,CM.LastName  
   ,CM.Email  
   ,CM.Mobile    
   ,Birthdate = CONVERT(VARCHAR, NULLIF(CM.Birthdate, ''), 101)  
            ,HRBirthdate = CONVERT(VARCHAR, NULLIF(CM.Birthdate, ''), 101)  
   ,CM.ProfileUpdatedOn  
   ,CM.ProfileUpdateDateByCandidate   
   ,CM.CountryID   
   ,CM.CityID  
   ,CM.Over18Age  
   ,CM.CreatedDate  
      ,CM.ModifiedDate  
     
   ,CAPC.CandidateAlternatePointOfContactID  
   ,CAPC.ContactName  
   ,CAPC.ContactNumber  
   ,CAPC.RelationshipOfContact  
     
   ,CPC.IsEmail  
   ,CPC.IsPhone  
   ,CPC.IsOther  
   ,CPC.OtherText  
   ,CPC.AlternativeContactInfo  
   ,CPC.IsSMS  
     
   ,VD.AddressID  
   ,VD.Address1  
   ,VD.Address2  
   ,VD.ZIPCodeID  
   ,VD.ZIPCode  
   ,VD.CityID  
   ,VD.CityName  
   ,VD.StateID  
   ,VD.StateName  
   ,VD.StateShortName  
   ,ISNULL(VD.CountryName, CMM.CountryName) AS CountryName  
   ,VD.CountryShortName  
   ,VD.MainAddress  
     
  FROM CandidateMaster CM WITH(NOLOCK)   
  LEFT JOIN CountryMaster CMM WITH(NOLOCK)   
   ON  CM.CountryID = CMM.CountryID   
  LEFT JOIN CandidateAlternatePointOfContact CAPC WITH(NOLOCK)  
   ON CAPC.CandidateID=CM.CandidateID  
  LEFT JOIN CandidatePreferredCommunication CPC WITH(NOLOCK)  
   ON CPC.CandidateID=CM.CandidateID  
  LEFT JOIN CandidateContactTxn CCT WITH(NOLOCK)  
   ON CCT.CandidateID=CM.CandidateID  
  LEFT JOIN vw_SC_AddressDetail VD  
   ON VD.AddressID=CCT.AddressID  
  WHERE CM.CandidateID=@CandidateID  
       
    END TRY  
    BEGIN CATCH  
        EXEC uspErrorHandling;  
    END CATCH;  
    SET NOCOUNT OFF;  
END;

GO

