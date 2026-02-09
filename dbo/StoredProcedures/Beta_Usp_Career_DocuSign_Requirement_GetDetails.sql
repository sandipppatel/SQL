
CREATE PROCEDURE [Beta_Usp_Career_DocuSign_Requirement_GetDetails]

/*
Author		:	Vaibhavi
Created ON.	:	21-11-2018
Description :	Get Requirement Details to display on onboarding
EXEC Beta_Usp_Career_DocuSign_Requirement_GetDetails @RequirementID = 45118				
*/

@RequirementID INT = NULL,
@CompanyID     INT = 1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT DISTINCT
                    rm.RequirementID,
                    rm.RequirementCode,
                    jtm.JobTitleText,
                    zm.ZIPCode,
                    ctm.CityName,
                    stm.StateShortName,
                    cttm.CountryShortName,
                    cm.ClientName,
                    stxn.StatusName,
                    EOT.EmploymentOATXNID,
                    OAM.ContractTypeID,
                    RM.ClientID
             FROM RequirementMaster rm WITH (NOLOCK)
                  INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON jtm.JobTitleID = rm.JobTitleID
                  INNER JOIN ClientMaster cm WITH (NOLOCK) ON cm.ClientID = rm.ClientID
                  LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID
                  LEFT JOIN AddressMaster am WITH (NOLOCK) ON rl.AddressID = am.AddressID
                  LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) ON zm.ZIPCodeID = am.ZIPCodeID
                  LEFT JOIN CityMaster ctm WITH (NOLOCK) ON ctm.CityID = zm.CityID
                  LEFT JOIN StateMaster stm WITH (NOLOCK) ON stm.StateID = ctm.StateID
                  LEFT JOIN CountryMaster cttm WITH (NOLOCK) ON stm.CountryID = cttm.CountryID
                  LEFT JOIN RequirementStatusTxn rstxn WITH (NOLOCK) ON rstxn.RequirementID = rm.RequirementID
                  LEFT JOIN StatusMaster stxn WITH (NOLOCK) ON rstxn.StatusID = stxn.StatusID
                  LEFT JOIN Selection S WITH (NOLOCK) ON S.RequirementID = @RequirementID
                                                         AND S.CompanyID = @CompanyID
                  JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                                                           AND SS.ActionID = 7
                  JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = SS.SelectionID
                                                             AND MS.ActionTaken = 7
                  LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = Ms.MultipleSelectionID
                  LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                  LEFT JOIN EmploymentOfferAcceptedTXN EOT WITH (NOLOCK) ON EOT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
             WHERE rm.RequirementID = @RequirementID
                   AND RM.CompanyID = @CompanyID;
             EXEC Beta_Usp_Career_GetRequirementContactPerson
                  @RequirementID;
             RETURN @RequirementID;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

