CREATE FUNCTION [dbo].[udf_GetCandidateDetailForMasking]
-- =============================================
-- Author:    Sandip Patel
-- Create date:   23 Jun 2020
-- Description:    To get candidate detail for masking
-- SELECT dbo.[udf_GetCandidateDetailForMasking](12, 2731, 179, 'P')
-- =============================================
(
-- Add the parameters for the function here
@CandidateID   INT     = 0,
@UserID        INT     = 0,
@RequirementID INT     = 0,
@Type          CHAR(1)
)
RETURNS VARCHAR(100)
AS
     BEGIN
         -- Declare the return variable here
         DECLARE @CandidateDtl VARCHAR(100)= NULL, @R VARCHAR(200);
         SET @R = ABS(CHECKSUM(PWDENCRYPT(N'')));
         IF @UserID <> 0
             BEGIN
                 SET @CandidateDtl =
                 (
                     SELECT CASE
                                WHEN NOT EXISTS
                     (
                         SELECT 1
                         FROM Selection S1 WITH (NOLOCK)
                              INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S1.SelectionID
                              INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                                                                             AND SS.ActionID = 7
                              LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
                              LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
                              LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
                         WHERE Ms.ActionTaken >= 5 --HSM.HiringStatusID = 2
                               AND S1.CandidateID = @CandidateID
                               AND EXISTS
                         (
                             SELECT TOP 1 1
                             FROM RequirementMaster RM WITH (NOLOCK)
                                  INNER JOIN ClientUserTxn CUT ON RM.ClientID = CUT.ClientID
                                  INNER JOIN UserMaster U ON U.UserID = CUT.UserID
                             WHERE RM.RequirementID = s1.RequirementID
                                   AND CUT.UserID = @UserID
                                   AND U.RoleID = 7
                         )
                     )
				 /* OR EXISTS
                     (
                         SELECT TOP 1 1
                         FROM Selection S1 WITH (NOLOCK)
                              INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S1.SelectionID
                              INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                                                                             
                                                                             
                              LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
                              LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
                              LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
                                                                                AND HSM.HiringStatusID = 1
                         WHERE  (MS.ActionTaken >= 5) AND S1.CandidateID = @CandidateID 
					--AND (EXISTS
     --                         (
     --                             SELECT TOP 1 1
     --                             FROM RequirementMaster RM WITH (NOLOCK)
     --                                  INNER JOIN ClientUserTxn CUT ON RM.ClientID = CUT.ClientID
     --                             INNER JOIN UserMaster U ON U.UserID = CUT.UserID
     --                                  WHERE RM.RequirementID = s1.RequirementID
     --                                        AND CUT.UserID = @UserID AND U.RoleID = 7
     --                         ))
                     )*/
                                THEN 
						  CASE
                                         WHEN @Type = 'E'
                                         THEN @R+RIGHT(cm.Email, LEN(cm.Email)+1-CHARINDEX('@', cm.Email, 1))
                                         WHEN @Type = 'P'
                                         THEN CASE WHEN cm.mobile <> '' and cm.mobile is not null THEN  
										  CONCAT(LEFT(cm.mobile, 3), '-XXX-XXXX')
									   ELSE 'XXX-XXX-XXXX' END
                                         WHEN @Type = 'L'
                                         THEN @R+'------'
                                         WHEN @Type = 'R'
								 THEN 'Resume:'+ @R +'------'
                                     END
                                ELSE 
							  CASE
                                         WHEN @Type = 'E'
                                         THEN cm.Email
                                         WHEN @Type = 'P'
                                         THEN cm.mobile
                                         WHEN @Type = 'L'
                                         THEN CM.CandidateAddress
                                         WHEN @Type = 'R'
								 THEN 'R'
                                     END
                            END
                     FROM dbo.vw_CandidateBasicDetail CM WITH (NOLOCK)
                     WHERE CandidateID = @CandidateID
                 );
             END;
         ELSE
         IF @RequirementID <> 0
             BEGIN
                 SET @CandidateDtl =
                 (
                     SELECT CASE
                                WHEN NOT EXISTS
                     (
                         SELECT 1
                         FROM Selection S1 WITH (NOLOCK)
                              INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S1.SelectionID
                              INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                                                                             AND SS.ActionID = 7
                              LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
                              LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
                              LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
                         WHERE MS.ActionTaken >= 5 --HSM.HiringStatusID = 2
                               AND S1.CandidateID = @CandidateID
                               AND EXISTS
                         (
                             SELECT TOP 1 1
                             FROM RequirementMaster RM WITH (NOLOCK)
                                  INNER JOIN ClientUserTxn CUT ON RM.ClientID = CUT.ClientID
                             WHERE RM.RequirementID = s1.RequirementID
                                   AND RM.RequirementID = @RequirementID
                         )
                     ) 
				/* OR 
				 EXISTS
                     (
                         SELECT TOP 1 1
                         FROM Selection S1 WITH (NOLOCK)
                              INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S1.SelectionID
                              INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                              LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
                              LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
                              LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
                                                                                AND HSM.HiringStatusID = 1
                         WHERE (MS.ActionTaken >= 5) AND S1.CandidateID = @CandidateID 
					--AND (EXISTS
     --                         (
     --                             SELECT TOP 1 1
     --                             FROM RequirementMaster RM WITH (NOLOCK)
     --                                  INNER JOIN ClientUserTxn CUT ON RM.ClientID = CUT.ClientID
     --                             WHERE RM.RequirementID = s1.RequirementID
     --                                   AND RM.RequirementID = @RequirementID
     --                         ))
                     )*/
                                THEN CASE
                                         WHEN @Type = 'E'
                                         THEN @R+RIGHT(cm.Email, LEN(cm.Email)+1-CHARINDEX('@', cm.Email, 1))
                                         WHEN @Type = 'P'
                                         THEN CASE WHEN cm.mobile <> '' and cm.mobile is not null THEN  
										  CONCAT(LEFT(cm.mobile, 3), '-XXX-XXXX')
									   ELSE 'XXX-XXX-XXXX' END
                                         WHEN @Type = 'L'
                                         THEN @R+'------'
								 WHEN @Type = 'R'
								 THEN 'Resume:'+ @R +'------'
                                     END
                                ELSE 
							  CASE
                                         WHEN @Type = 'E'
                                         THEN cm.Email
                                         WHEN @Type = 'P'
                                         THEN cm.mobile
                                         WHEN @Type = 'L'
                                         THEN CM.CandidateAddress
								 WHEN @Type = 'R'
								 THEN 'R'
                                     END
                            END
                     FROM dbo.vw_CandidateBasicDetail CM WITH (NOLOCK)
                     WHERE CandidateID = @CandidateID
                 );
             END;
         -- Return the result of the function
         RETURN @CandidateDtl;
     END;

GO

