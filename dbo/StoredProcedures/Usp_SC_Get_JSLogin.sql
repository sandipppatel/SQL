
CREATE PROCEDURE [Usp_SC_Get_JSLogin]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	2017-12-05
-- Description:	Check for candidate/jobseeker for sourceabled with email and password - Login
-- exec Usp_SC_Get_JSLogin 'js2@aug.com','GfYKhrnzXLk='
-- EXEC Usp_SC_Get_JSLogin '1111vaibhaviraval@rangam.com', 'kaa8OnRiIi14coSiVOxutrcoVqPkgeJMDFzs4RHQl52JsQc2B1Bh5Q0WX2ArmreXcc9GMOH1XwM='
-- Update: By Vaibhavi Raval - removed flag = 8 : allowed login CAB 5152
-- =============================================
-- Add the parameters for the stored procedure here
--DECLARE
@UserEmail NVARCHAR(255) = '',
@Password  NVARCHAR(100) = ''
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         BEGIN TRY
             -- Insert statements for procedure here
             DECLARE @CID INT= 0, @IsActive BIT= 0;
             DECLARE @SSN NVARCHAR(100)= NULL, @EmploymentOATXNID INT= 0, @ContractTypeID INT= 0, @ClientID INT= 0; -- @NewClientID INT= 0;
             IF @Password IS NOT NULL
                AND @Password <> ''
                 BEGIN
                     SET @SSN =
                     (
                         SELECT [dbo].Udf_SC_EncryDecry(@Password, 0)
                     );
                 END;
             SET @IsActive = (CASE
                                  WHEN EXISTS
                             (
                                 SELECT 1
                                 FROM CandidateFlag CF WITH (NOLOCK)
                                      LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = CF.CandidateID
                                                                                    AND CF.FlagID IN(4)
                                 WHERE CM.Email = @UserEmail
                             )
                                  THEN 0
                                  ELSE 1
                              END);
             SELECT TOP 1 @EmploymentOATXNID = EmploymentOATXNID,
                          @ContractTypeID = OAM.ContractTypeID,
                          @ClientID = RM.ClientID
             FROM CandidateMaster CM WITH (NOLOCK)
                  INNER JOIN Selection S WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = Ms.MultipleSelectionID
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.selectionID = s.selectionID
                                                                 AND SS.actionid = Ms.ActionTaken
                  LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
             WHERE Ms.ActionTaken = 7
                   AND SS.Actionid = 7
                   AND CM.Email = @UserEmail
                   AND OAM.HiringStatusID = 1;
             SELECT TOP 1 @EmploymentOATXNID = EmploymentOATXNID,
                          @ContractTypeID = OAM.ContractTypeID,
						  @ClientID = RM.ClientID
             FROM CandidateMaster CM WITH (NOLOCK)
                  INNER JOIN Selection S WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = Ms.MultipleSelectionID
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.selectionID = s.selectionID
                                                                 AND SS.actionid = Ms.ActionTaken
                  LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
             WHERE Ms.ActionTaken = 7
                   AND SS.Actionid = 7
                   AND CM.Email = @UserEmail
                   AND OAM.HiringStatusID = 2;
             IF @SSN IS NOT NULL
                AND @SSN <> ''
                AND LEN(@SSN) = 4
                 BEGIN
                     SELECT CM.CandidateID,
                            CM.Email,
                            @IsActive AS IsActive,
                            CM.Password,
                            CASE
                                WHEN CM.MiddleName IS NOT NULL
                                     AND CM.MiddleName <> ''
                                THEN(CM.FirstName+' '+CM.MiddleName+' '+CM.LastName)
                                ELSE CM.FirstName+' '+CM.LastName
                            END AS DisplayUserName,
                            IsHired = CASE
                                          WHEN Hired.CandidateID > 0
                                          THEN 1
                                          ELSE 0
                                      END,
                            @EmploymentOATXNID AS EmploymentOATXNID,
                            @ContractTypeID AS ContractTypeID,
                            @ClientID AS ClientID,
                            IsCurrentHired = CASE
                                                 WHEN timesheet.CandidateID > 0
                                                 THEN 1
                                                 ELSE 0
                                             END,
                            IsTimesheetEnable = CASE
                                                    WHEN 1 =
                     (
                         SELECT 1
                         FROM ClientMenuConfig WITH (NOLOCK)
                         WHERE MenuMasterID = 10
                               AND ClientID = @ClientID
                               AND HasAccess = 1
							   AND EXISTS(SELECT 1 FROM RequirementMaster RM WITH(NOLOCK) WHERE RM.RequirementID = timesheet.RequirementID AND RM.TimeSheetEntryID = 2)
                     )
                                                    THEN 1
                                                    ELSE 0
                                                END,
						  CM.CompanyID
                     FROM CandidateMaster CM WITH (NOLOCK)
                          LEFT JOIN vw_SC_HiredCandidateList hired ON hired.CandidateID = CM.CandidateID
                          LEFT JOIN vw_SC_CurrentHiredCandidateListFinance timesheet ON timesheet.CandidateID = CM.CandidateID						  
                     WHERE CM.Email = @UserEmail
                           AND @SSN = CASE
                                          WHEN CM.SSN IS NOT NULL
                                               AND CM.SSN <> ''
                                          THEN RIGHT([dbo].Udf_SC_EncryDecry(CM.SSN, 0), 4)
                                          ELSE ''
                                      END;
                 END;
             ELSE
                 BEGIN
                     SELECT CM.CandidateID,
                            CM.Email,
                            @IsActive AS IsActive,
                            CM.Password,
                            CASE
                                WHEN CM.MiddleName IS NOT NULL
                                     AND CM.MiddleName <> ''
                                THEN(CM.FirstName+' '+CM.MiddleName+' '+CM.LastName)
                                ELSE CM.FirstName+' '+CM.LastName
          END AS DisplayUserName,
                            IsHired = CASE
                                          WHEN Hired.CandidateID > 0
                                          THEN 1
                                          ELSE 0
                                      END,
                            @EmploymentOATXNID AS EmploymentOATXNID,
                            @ContractTypeID AS ContractTypeID,
                            @ClientID AS ClientID,
                            IsCurrentHired = CASE
                                                 WHEN timesheet.CandidateID > 0
                                                 THEN 1
                                                 ELSE 0
                                             END,
                            IsTimesheetEnable = CASE
                                                    WHEN 1 =
                     (
                         SELECT 1
                         FROM ClientMenuConfig WITH (NOLOCK)
                         WHERE MenuMasterID = 10
                               AND ClientID = @ClientID
                               AND HasAccess = 1
							   AND EXISTS(SELECT 1 FROM RequirementMaster RM WITH(NOLOCK) WHERE RM.RequirementID = timesheet.RequirementID AND RM.TimeSheetEntryID = 2)
                     )
                                                    THEN 1
                                                    ELSE 0
                                                END,
						  CM.CompanyID
                     FROM CandidateMaster CM WITH (NOLOCK)
                          LEFT JOIN vw_SC_HiredCandidateList hired ON hired.CandidateID = CM.CandidateID
                          LEFT JOIN vw_SC_CurrentHiredCandidateListFinance timesheet ON timesheet.CandidateID = CM.CandidateID
                     WHERE CM.Email = @UserEmail
                           AND CM.Password = @Password;
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

