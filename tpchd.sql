
-- P11
CREATE OR REPLACE FUNCTION tpchd.lineitem_rls_predicate_p11(
  object_schema IN VARCHAR2,
  object_name   IN VARCHAR2
) RETURN VARCHAR2
AUTHID CURRENT_USER
AS
    v_user     VARCHAR2(100);
    v_has_role NUMBER;
BEGIN
    SELECT SYS_CONTEXT('USERENV', 'SESSION_USER')
    INTO v_user
    FROM dual;

    SELECT COUNT(*)
    INTO v_has_role
    FROM tpchd.user_roles
    WHERE username = v_user
      AND role_name = 'TPCH_RLS_ROLE';

    IF v_has_role > 0 THEN
        RETURN q'[
            EXISTS (
                SELECT 1
                FROM tpchd.orders o
                JOIN tpchd.customer c ON o.o_custkey = c.c_custkey
                JOIN tpchd.nation nc ON c.c_nationkey = nc.n_nationkey
                JOIN tpchd.region rc ON nc.n_regionkey = rc.r_regionkey
                JOIN tpchd.partsupp ps ON lineitem.l_partkey = ps.ps_partkey AND ps.ps_suppkey = lineitem.l_suppkey
                JOIN tpchd.supplier s ON ps.ps_suppkey = s.s_suppkey
                JOIN tpchd.nation ns ON ns.n_nationkey = s.s_nationkey
                JOIN tpchd.region rs ON ns.n_regionkey = rs.r_regionkey
                WHERE o.o_orderkey = lineitem.l_orderkey
                  AND rc.r_name = rs.r_name
            )
        ]';
    ELSE
        RETURN '1=2';
    END IF;
END lineitem_rls_predicate_p11;
/

BEGIN
    DBMS_RLS.ADD_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'LINEITEM',
        policy_name     => 'P11',
        function_schema => 'TPCHD',
        policy_function => 'lineitem_rls_predicate_p11',
        statement_types => 'SELECT',
        update_check    => FALSE,
        enable          => TRUE
    );
END;
/

BEGIN
    DBMS_RLS.enable_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'LINEITEM',
        policy_name     => 'P11',
        enable => false
    );
END;

/

BEGIN
  DBMS_RLS.ALTER_POLICY(
    object_schema   => 'TPCHD',
        object_name     => 'LINEITEM',
        policy_name     => 'P11',
        function_schema => 'TPCHD',
        policy_function => 'lineitem_rls_predicate_p11',
        statement_types => 'SELECT',
    policy_type     => DBMS_RLS.STATIC
  );
END;
/
    EXEC DBMS_RLS.DROP_POLICY(
         'TPCHD',
        'LINEITEM',
    'P11'
    );
    
    -- Drop P11 if it exists (ignore "policy does not exist")
BEGIN
  DBMS_RLS.DROP_POLICY(
    object_schema => 'TPCHD',
    object_name   => 'LINEITEM',
    policy_name   => 'P11'
  );
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -28102 THEN
      RAISE;
    END IF;
END;
/

-- Recreate P11 as STATIC
BEGIN
  DBMS_RLS.ADD_POLICY(
    object_schema    => 'TPCHD',
    object_name      => 'LINEITEM',
    policy_name      => 'P11',
    function_schema  => 'TPCHD',
    policy_function  => 'lineitem_rls_predicate_p11',
    statement_types  => 'SELECT',
    update_check     => FALSE,
    enable           => TRUE,
    policy_type      => DBMS_RLS.STATIC
  );
END;
/

-- P12
CREATE OR REPLACE FUNCTION tpchd.orders_rls_predicate_p12(
  object_schema IN VARCHAR2,
  object_name   IN VARCHAR2
) RETURN VARCHAR2
AUTHID CURRENT_USER
AS
    v_user     VARCHAR2(100);
    v_has_role NUMBER;
BEGIN
    SELECT SYS_CONTEXT('USERENV', 'SESSION_USER')
    INTO v_user
    FROM dual;

    SELECT COUNT(*)
    INTO v_has_role
    FROM tpchd.user_roles
    WHERE username = v_user
      AND role_name = 'TPCH_RLS_ROLE';

    IF v_has_role > 0 THEN
        RETURN q'[
            EXISTS (
                SELECT 1
                FROM tpchd.lineitem l
                WHERE l.l_orderkey = orders.o_orderkey
                  AND l.l_discount BETWEEN 0.05 AND 0.10
                  AND l.l_extendedprice * (1 - l.l_discount) > 1000
            )
        ]';
    ELSE
        RETURN '1=2';
    END IF;
END orders_rls_predicate_p12;
/

BEGIN
    DBMS_RLS.ADD_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'ORDERS',
        policy_name     => 'P12',
        function_schema => 'TPCHD',
        policy_function => 'orders_rls_predicate_p12',
        statement_types => 'SELECT',
        update_check    => FALSE,
        enable          => TRUE
    );
END;
/

BEGIN
    DBMS_RLS.enable_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'ORDERS',
        policy_name     => 'P12',
        enable => false
    );
END;
/

-- P13
CREATE OR REPLACE FUNCTION tpchd.orders_rls_predicate_p13(
  object_schema IN VARCHAR2,
  object_name   IN VARCHAR2
) RETURN VARCHAR2
AUTHID CURRENT_USER
AS
    v_user     VARCHAR2(100);
    v_has_role NUMBER;
BEGIN
    SELECT SYS_CONTEXT('USERENV', 'SESSION_USER')
    INTO v_user
    FROM dual;

    SELECT COUNT(*)
    INTO v_has_role
    FROM tpchd.user_roles
    WHERE username = v_user
      AND role_name = 'TPCH_RLS_ROLE';

    IF v_has_role > 0 THEN
        RETURN q'[
            EXISTS (
                SELECT 1
                FROM tpchd.customer c
                JOIN tpchd.nation n ON n.n_nationkey = c.c_nationkey
                JOIN tpchd.region r ON n.n_regionkey = r.r_regionkey
                WHERE orders.o_custkey = c.c_custkey
                  AND r.r_name = 'EUROPE'
            )
        ]';
    ELSE
        RETURN '1=2';
    END IF;
END orders_rls_predicate_p13;
/

BEGIN
    DBMS_RLS.ADD_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'ORDERS',
        policy_name     => 'P13',
        function_schema => 'TPCHD',
        policy_function => 'orders_rls_predicate_p13',
        statement_types => 'SELECT',
        update_check    => FALSE,
        enable          => TRUE
    );
END;
/

BEGIN
    DBMS_RLS.enable_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'ORDERS',
        policy_name     => 'P13',
        enable => false
    );
END;
/
select * from user_policies;
-- P14
CREATE OR REPLACE FUNCTION tpchd.customer_rls_predicate_p14(
  object_schema IN VARCHAR2,
  object_name   IN VARCHAR2
) RETURN VARCHAR2
AUTHID CURRENT_USER
AS
    v_user     VARCHAR2(100);
    v_has_role NUMBER;
BEGIN
    SELECT SYS_CONTEXT('USERENV', 'SESSION_USER')
    INTO v_user
    FROM dual;

    SELECT COUNT(*)
    INTO v_has_role
    FROM tpchd.user_roles
    WHERE username = v_user
      AND role_name = 'TPCH_RLS_ROLE';

    IF v_has_role > 0 THEN
        RETURN q'[
            EXISTS (
                SELECT 1
                FROM tpchd.nation n
                JOIN tpchd.region r ON n.n_regionkey = r.r_regionkey
                WHERE customer.c_nationkey = n.n_nationkey
                  AND r.r_name = 'ASIA'
            )
            AND customer.c_acctbal > 1000
        ]';
    ELSE
        RETURN '1=2';
    END IF;
END customer_rls_predicate_p14;
/

BEGIN
    DBMS_RLS.ADD_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'CUSTOMER',
        policy_name     => 'P14',
        function_schema => 'TPCHD',
        policy_function => 'customer_rls_predicate_p14',
        statement_types => 'SELECT',
        update_check    => FALSE,
        enable          => TRUE
    );
END;
/

BEGIN
    DBMS_RLS.enable_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'CUSTOMER',
        policy_name     => 'P14',
        enable => false
    );
END;
/
select * from user_policies;
-- P15
CREATE OR REPLACE FUNCTION tpchd.customer_rls_predicate_p15(
  object_schema IN VARCHAR2,
  object_name   IN VARCHAR2
) RETURN VARCHAR2
AUTHID CURRENT_USER
AS
    v_user     VARCHAR2(100);
    v_has_role NUMBER;
BEGIN
    SELECT SYS_CONTEXT('USERENV', 'SESSION_USER')
    INTO v_user
    FROM dual;

    SELECT COUNT(*)
    INTO v_has_role
    FROM tpchd.user_roles
    WHERE username = v_user
      AND role_name = 'TPCH_RLS_ROLE';

    IF v_has_role > 0 THEN
        RETURN q'[
            EXISTS (
                SELECT 1
                FROM tpchd.orders o
                JOIN tpchd.lineitem l ON l.l_orderkey = o.o_orderkey
                WHERE o.o_custkey    = customer.c_custkey
                  AND o.o_orderdate >= SYSDATE - 90
                  AND l.l_quantity       > 100
            )
        ]';
    ELSE
        RETURN '1=2';
    END IF;
END customer_rls_predicate_p15;
/

BEGIN
    DBMS_RLS.ADD_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'CUSTOMER',
        policy_name     => 'P15',
        function_schema => 'TPCHD',
        policy_function => 'customer_rls_predicate_p15',
        statement_types => 'SELECT',
        update_check    => FALSE,
        enable          => TRUE
    );
END;
/

BEGIN
    DBMS_RLS.enable_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'CUSTOMER',
        policy_name     => 'P15',
        enable => false
    );
END;
/
select * from user_policies;

-- P16
CREATE OR REPLACE FUNCTION tpchd.lineitem_rls_predicate_p16(
  object_schema IN VARCHAR2,
  object_name   IN VARCHAR2
) RETURN VARCHAR2
AUTHID CURRENT_USER
AS
    v_user     VARCHAR2(100);
    v_has_role NUMBER;
BEGIN
    SELECT SYS_CONTEXT('USERENV', 'SESSION_USER')
    INTO v_user
    FROM dual;

    SELECT COUNT(*)
    INTO v_has_role
    FROM tpchd.user_roles
    WHERE username = v_user
      AND role_name = 'TPCH_RLS_ROLE';

    IF v_has_role > 0 THEN
        RETURN q'[
           ( SELECT
      (
        (SELECT COUNT(*)
         FROM tpchd.lineitem all_li
           JOIN tpchd.orders   all_o ON all_li.l_orderkey = all_o.o_orderkey
           JOIN tpchd.customer all_c ON all_o.o_custkey   = all_c.c_custkey
           JOIN tpchd.nation   all_n ON all_c.c_nationkey = all_n.n_nationkey
           JOIN tpchd.region   all_r ON all_n.n_regionkey = all_r.r_regionkey
         WHERE all_li.l_suppkey = lineitem.l_suppkey
           AND all_li.l_partkey  = lineitem.l_partkey
           AND all_r.r_regionkey = (
             SELECT r2.r_regionkey
             FROM tpchd.customer me
               JOIN tpchd.nation n2 ON me.c_nationkey = n2.n_nationkey
               JOIN tpchd.region r2 ON n2.n_regionkey = r2.r_regionkey
             WHERE me.c_name = 'Customer#000001111'
           )
        ) /
        (SELECT COUNT(*)
         FROM tpchd.lineitem all2
         WHERE all2.l_suppkey = lineitem.l_suppkey
           AND all2.l_partkey  = lineitem.l_partkey
        )
      )
    FROM dual
  ) >= 0.20
        ]';
    ELSE
        RETURN '1=2';
    END IF;
END lineitem_rls_predicate_p16;
/

BEGIN
    DBMS_RLS.ADD_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'LINEITEM',
        policy_name     => 'P16',
        function_schema => 'TPCHD',
        policy_function => 'lineitem_rls_predicate_p16',
        statement_types => 'SELECT',
        update_check    => FALSE,
        enable          => TRUE
    );
END;
/

BEGIN
    DBMS_RLS.enable_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'LINEITEM',
        policy_name     => 'P16',
        enable => FALSE
    );
END;
/
BEGIN
  DBMS_RLS.DROP_POLICY (
    object_schema   => 'TPCHD',
        object_name     => 'LINEITEM',
        policy_name     => 'P16'  -- The name of the redaction policy
  );
END;
/

--P17
CREATE OR REPLACE FUNCTION tpchd.customer_rls_predicate_p17(
  object_schema IN VARCHAR2,
  object_name   IN VARCHAR2
) RETURN VARCHAR2
AUTHID CURRENT_USER
AS
BEGIN
    RETURN q'[
      NOT EXISTS (
        SELECT 1
        FROM tpchd.orders o
        WHERE o.o_custkey = customer.c_custkey
          AND o.o_orderstatus = 'F'
      )
      AND (
        SELECT COUNT(*)
        FROM tpchd.orders o2
        WHERE o2.o_custkey   = customer.c_custkey
          AND o2.o_orderdate >= SYSDATE - 365
      ) >= 5
    ]';
END customer_rls_predicate_p17;
/

BEGIN
    DBMS_RLS.ADD_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'CUSTOMER',
        policy_name     => 'P17',
        function_schema => 'TPCHD',
        policy_function => 'customer_rls_predicate_p17',
        statement_types => 'SELECT',
        update_check    => FALSE,
        enable          => TRUE
    );
END;
/
BEGIN
    DBMS_RLS.enable_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'customer',
        policy_name     => 'P17',
        enable => false
    );
END;
/
--p18
-- P18
CREATE OR REPLACE FUNCTION tpchd.supplier_rls_predicate_p18(
  object_schema IN VARCHAR2,
  object_name   IN VARCHAR2
) RETURN VARCHAR2
AUTHID CURRENT_USER
AS
    v_user     VARCHAR2(100);
    v_has_role NUMBER;
BEGIN
    -- Get the current session user
    SELECT SYS_CONTEXT('USERENV', 'SESSION_USER')
    INTO v_user
    FROM dual;

    -- Check if the user has the required role
    SELECT COUNT(*)
    INTO v_has_role
    FROM tpchd.user_roles
    WHERE username = v_user
      AND role_name = 'TPCH_RLS_ROLE';

    -- If the user has the role, apply the policy predicate
    IF v_has_role > 0 THEN
        RETURN q'[
            EXISTS (
                SELECT 1
                FROM tpchd.partsupp ps
                JOIN tpchd.part p
                  ON ps.ps_partkey = p.p_partkey
                WHERE ps.ps_suppkey = tpchd.supplier.s_suppkey
                  AND UPPER(p.p_type) = UPPER('small brushed copper')
            )
        ]';
    ELSE
        -- Otherwise, block all access
        RETURN '1=2';
    END IF;
END supplier_rls_predicate_p18;
/

BEGIN
    DBMS_RLS.ADD_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'SUPPLIER',
        policy_name     => 'P18',
        function_schema => 'TPCHD',
        policy_function => 'supplier_rls_predicate_p18',
        statement_types => 'SELECT',
        update_check    => FALSE,
        enable          => TRUE
    );
END;
/

BEGIN
    DBMS_RLS.ENABLE_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'SUPPLIER',
        policy_name     => 'P18',
        enable          => TRUE
    );
END;
/
select * from user_policies;
-- P19
CREATE OR REPLACE FUNCTION tpchd.part_rls_predicate_p19(
  object_schema IN VARCHAR2,
  object_name   IN VARCHAR2
) RETURN VARCHAR2
AUTHID CURRENT_USER
AS
    v_user     VARCHAR2(100);
    v_has_role NUMBER;
BEGIN
    DBMS_RLS.ENABLE_POLICY('TPCHD', 'SUPPLIER', 'P18',FALSE);
    -- Get current session user
    SELECT SYS_CONTEXT('USERENV', 'SESSION_USER')
    INTO v_user
    FROM dual;

    -- Check if user has TPCH_RLS_ROLE
    SELECT COUNT(*)
    INTO v_has_role
    FROM tpchd.user_roles
    WHERE username = v_user
      AND role_name = 'TPCH_RLS_ROLE';

    -- Apply predicate only if user has the role
    IF v_has_role > 0 THEN
        RETURN q'[
            EXISTS (
                SELECT 1
                FROM tpchd.partsupp ps
                JOIN tpchd.supplier s ON ps.ps_suppkey = s.s_suppkey
                JOIN tpchd.nation   n ON s.s_nationkey = n.n_nationkey
                JOIN tpchd.region   r ON n.n_regionkey = r.r_regionkey
                WHERE ps.ps_partkey = tpchd.part.p_partkey
                  AND r.r_name = 'EUROPE'
            )
        ]';
    ELSE
        -- Block access if role not granted
        RETURN '1=2';
    END IF;
    DBMS_RLS.ENABLE_POLICY('TPCHD', 'SUPPLIER', 'P18',TRUE);
END part_rls_predicate_p19;
/

BEGIN
    DBMS_RLS.ADD_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'PART',
        policy_name     => 'P19',
        function_schema => 'TPCHD',
        policy_function => 'part_rls_predicate_p19',
        statement_types => 'SELECT',
        update_check    => FALSE,
        enable          => TRUE
    );
END;
/

BEGIN
    DBMS_RLS.ENABLE_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'PART',
        policy_name     => 'P19',
        enable          => false
    );
END;
/
select * from user_policies;
--p20
-- P20
CREATE OR REPLACE FUNCTION tpchd.part_rls_predicate_p20(
  object_schema IN VARCHAR2,
  object_name   IN VARCHAR2
) RETURN VARCHAR2
AUTHID CURRENT_USER
AS
    v_user     VARCHAR2(100);
    v_has_role NUMBER;
BEGIN
    -- Get current session user
    SELECT SYS_CONTEXT('USERENV', 'SESSION_USER')
    INTO v_user
    FROM dual;

    -- Check if user has TPCH_RLS_ROLE
    SELECT COUNT(*)
    INTO v_has_role
    FROM tpchd.user_roles
    WHERE username = v_user
      AND role_name = 'TPCH_RLS_ROLE';

    -- Apply predicate only if user has the role
    IF v_has_role > 0 THEN
        RETURN q'[
            (
              SELECT AVG(ps.ps_supplycost)
              FROM tpchd.partsupp ps
              WHERE ps.ps_partkey = part.p_partkey
            ) < 50
        ]';
    ELSE
        -- Block access if role not granted
        RETURN '1=2';
    END IF;
END part_rls_predicate_p20;
/

BEGIN
    DBMS_RLS.ADD_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'PART',
        policy_name     => 'P20',
        function_schema => 'TPCHD',
        policy_function => 'part_rls_predicate_p20',
        statement_types => 'SELECT',
        update_check    => FALSE,
        enable          => TRUE
    );
END;
/

BEGIN
    DBMS_RLS.ENABLE_POLICY(
        object_schema   => 'TPCHD',
        object_name     => 'PART',
        policy_name     => 'P20',
        enable          => false
    );
END;
/

commit;
select * from user_policies;

SELECT COUNT(*)
         FROM lineitem all_li
           JOIN orders   all_o ON all_li.l_orderkey = all_o.o_orderkey
           JOIN customer all_c ON all_o.o_custkey   = all_c.c_custkey
           JOIN nation   all_n ON all_c.c_nationkey = all_n.n_nationkey
           JOIN region   all_r ON all_n.n_regionkey = all_r.r_regionkey
         WHERE all_li.l_suppkey = all_li.l_suppkey
           AND all_li.l_partkey  = all_li.l_partkey
           AND all_r.r_regionkey = (
             SELECT r2.r_regionkey
             FROM customer me
               JOIN nation n2 ON me.c_nationkey = n2.n_nationkey
               JOIN region r2 ON n2.n_regionkey = r2.r_regionkey
             WHERE me.c_name = 'Customer#000001111');
select * from lineitem;
select * from region;